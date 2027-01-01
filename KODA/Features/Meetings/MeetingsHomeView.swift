import SwiftUI

/// Meetings Home Screen (All Meetings) — matches the HTML design reference:
/// - Clean top header with `KODA` wordmark, vertical kebab menu, and avatar
/// - Greeting + live listening subline
/// - Actual KODA device status strip (shows connecting state + celebration popup when paired)
/// - `All` / `Team` / `Personal` pill filters
/// - Fully scrollable vertical meetings list with 6 vibrant edge colors
struct MeetingsHomeView: View {
    @Environment(AuthStore.self) private var authStore
    @Environment(MeetingInvalidationStore.self) private var invalidation
    @Environment(ToastManager.self) private var toast

    let onOpenMeeting: (Meeting) -> Void
    let onOpenDeviceSettings: () -> Void

    @State private var filter: MeetingFilter = .all
    @State private var meetings: [Meeting] = []
    @State private var activeDevice: KodaDevice?
    @State private var deviceState: DeviceStatusStrip.ConnectionState = .offline
    @State private var showConnectedPopup = false
    @State private var hasPlayedConnectAnimation = false

    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var showOverflowMenu = false

    private let meetingsService = MeetingsService()
    private let devicesService = DevicesService()

    private var filteredMeetings: [Meeting] {
        switch filter {
        case .all: return meetings
        case .team: return meetings.filter { $0.type == .team }
        case .personal: return meetings.filter { $0.type == .personal }
        }
    }

    private var hasLiveMeeting: Bool {
        meetings.contains { $0.status == .recording }
    }

    private var weeklyCount: Int {
        meetings.filter { $0.status != .archived }.count
    }

    private var greeting: GreetingGenerator.Result {
        if hasLiveMeeting {
            return GreetingGenerator.Result(
                salutation: "Hey there, \(authStore.currentUser.firstName)",
                subline: "A meeting is in progress — KODA's listening."
            )
        }
        return GreetingGenerator.generate(
            name: authStore.currentUser.firstName,
            weeklyMeetingCount: weeklyCount,
            deviceConnected: activeDevice != nil
        )
    }

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                // Header
                HStack {
                    KodaWordmark(kodColor: KodaColors.onSurface, fontSize: 25, letterSpacing: 4.0)

                    Spacer()

                    HStack(spacing: 14) {
                        Button {
                            showOverflowMenu = true
                        } label: {
                            VStack(spacing: 3) {
                                ForEach(0..<3, id: \.self) { _ in
                                    Circle()
                                        .fill(KodaColors.muted)
                                        .frame(width: 3.5, height: 3.5)
                                }
                            }
                            .frame(width: 32, height: 32)
                            .contentShape(Rectangle())
                        }

                        Circle()
                            .fill(Color(hex: "#2A2A2D"))
                            .frame(width: 34, height: 34)
                            .overlay(
                                Text(authStore.currentUser.initial)
                                    .font(KodaFont.bold(13))
                                    .foregroundStyle(KodaColors.onSurface)
                            )
                            .overlay(
                                Circle().stroke(Color(hex: "#3A3A3E"), lineWidth: 1)
                            )
                    }
                }
                .padding(.horizontal, KodaSpacing.pageMargin)
                .frame(height: 60)
                .background(KodaColors.backgroundMain)
                .overlay(alignment: .bottom) {
                    Rectangle().fill(KodaColors.borderSubtle).frame(height: 1)
                }

                // Vertical ScrollView (explicitly framed so it ALWAYS scrolls smoothly)
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 16) {
                        // Greeting
                        VStack(alignment: .leading, spacing: 5) {
                            Text(greeting.salutation)
                                .font(KodaFont.bold(22))
                                .foregroundStyle(KodaColors.onSurface)

                            Text(greeting.subline)
                                .font(KodaFont.regular(14))
                                .foregroundStyle(KodaColors.muted)
                        }

                        // Device status strip (only shows connecting animation if a paired device exists)
                        DeviceStatusStrip(
                            state: deviceState,
                            batteryLevel: activeDevice?.batteryLevel ?? 0,
                            onTap: {
                                if activeDevice == nil {
                                    onOpenDeviceSettings()
                                } else {
                                    triggerDeviceConnectShowcase()
                                }
                            }
                        )

                        // Filter pills
                        FilterPills(active: $filter)

                        // Meetings list
                        if isLoading && filteredMeetings.isEmpty {
                            HStack {
                                Spacer()
                                KodaGeometricLoader()
                                Spacer()
                            }
                            .padding(.vertical, 48)
                        } else if let errorMessage, meetings.isEmpty {
                            VStack(spacing: 10) {
                                Image(systemName: "exclamationmark.triangle")
                                    .font(.system(size: 36))
                                    .foregroundStyle(KodaColors.muted.opacity(0.3))
                                Text(errorMessage)
                                    .font(KodaFont.medium(14))
                                    .foregroundStyle(KodaColors.muted.opacity(0.55))
                                Button("Retry") {
                                    Task { await loadData() }
                                }
                                .font(KodaFont.medium(14))
                                .foregroundStyle(KodaColors.brandOrange)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 48)
                        } else if filteredMeetings.isEmpty {
                            emptyState
                        } else {
                            VStack(spacing: 12) {
                                ForEach(filteredMeetings) { meeting in
                                    MeetingCard(meeting: meeting) { tapped in
                                        if tapped.status == .archived {
                                            toast.showInfo("This meeting is archived")
                                            return
                                        }
                                        onOpenMeeting(tapped)
                                    }
                                }
                            }
                        }

                        // Clearance for floating tab bar & mic FAB
                        Color.clear.frame(height: 112)
                    }
                    .padding(.horizontal, KodaSpacing.pageMargin)
                    .padding(.top, 20)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .scrollBounceBehavior(.always)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .refreshable {
                    await loadData(playDeviceAnimation: false)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(KodaColors.backgroundMain.ignoresSafeArea())

            // Brief celebration popup when a connected device finishes handshaking
            DeviceConnectedOverlay(isPresented: $showConnectedPopup)
        }
        .confirmationDialog("Meetings", isPresented: $showOverflowMenu, titleVisibility: .hidden) {
            Button("Refresh meetings") {
                Task { await loadData(playDeviceAnimation: false) }
            }
            Button("Manage KODA device") {
                onOpenDeviceSettings()
            }
            Button("Cancel", role: .cancel) {}
        }
        .task {
            await loadData(playDeviceAnimation: !hasPlayedConnectAnimation)
        }
        .onAppear {
            if invalidation.consumeDirty() {
                Task { await loadData(playDeviceAnimation: false) }
            }
        }
    }

    private var emptyState: some View {
        let message: String
        switch filter {
        case .team: message = "No team meetings yet."
        case .personal: message = "No personal meetings yet."
        case .all: message = "No meetings yet. Start recording!"
        }

        return VStack(spacing: 12) {
            Image(systemName: "calendar.badge.exclamationmark")
                .font(.system(size: 38))
                .foregroundStyle(KodaColors.muted.opacity(0.28))
            Text(message)
                .font(KodaFont.medium(14))
                .foregroundStyle(KodaColors.muted.opacity(0.55))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 52)
    }

    private func loadData(playDeviceAnimation: Bool = false) async {
        isLoading = true
        errorMessage = nil

        do {
            async let fetchedMeetings = meetingsService.getMeetings(filter: .all)
            async let fetchedDevice = try? devicesService.getActivePaired()
            meetings = try await fetchedMeetings
            let paired = (await fetchedDevice) ?? nil
            activeDevice = paired

            if paired != nil {
                if playDeviceAnimation {
                    hasPlayedConnectAnimation = true
                    triggerDeviceConnectShowcase()
                } else {
                    deviceState = .connected
                }
            } else {
                deviceState = .offline
            }
        } catch {
            errorMessage = "Failed to load meetings."
            toast.showError(error.localizedDescription)
        }

        isLoading = false
    }

    /// Plays the smooth "CONNECTING TO KODA…" → floating device celebration → "CONNECTED" transition.
    private func triggerDeviceConnectShowcase() {
        Task {
            withAnimation(.easeInOut(duration: 0.25)) {
                deviceState = .connecting
            }
            try? await Task.sleep(nanoseconds: 550_000_000)
            withAnimation(.spring(response: 0.42, dampingFraction: 0.74)) {
                showConnectedPopup = true
            }
            Haptics.success()
            try? await Task.sleep(nanoseconds: 1_550_000_000)
            withAnimation(.easeInOut(duration: 0.3)) {
                showConnectedPopup = false
                deviceState = .connected
            }
        }
    }
}
