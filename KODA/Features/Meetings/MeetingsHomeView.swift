import SwiftUI

@MainActor
/// Meetings Home Screen — mirrors `app/(main)/(tabs)/index.tsx`.
struct MeetingsHomeView: View {
    @Environment(AuthStore.self) private var authStore
    @Environment(MeetingInvalidationStore.self) private var invalidation
    @Environment(ToastManager.self) private var toast

    let onOpenMeeting: (Meeting) -> Void
    let onOpenDeviceSettings: () -> Void

    @State private var filter: MeetingFilter = .all
    @State private var meetings: [Meeting] = []
    @State private var activeDevice: KodaDevice?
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

    private var weeklyCount: Int {
        meetings.filter { $0.status != .archived }.count
    }

    private var greeting: GreetingGenerator.Result {
        GreetingGenerator.generate(
            name: authStore.currentUser.firstName,
            weeklyMeetingCount: weeklyCount,
            deviceConnected: activeDevice != nil
        )
    }

    var body: some View {
        VStack(spacing: 0) {
            // Top bar
            HStack {
                KodaWordmark(kodColor: KodaColors.onSurface, fontSize: 24, letterSpacing: 2.2)

                Spacer()

                HStack(spacing: 14) {
                    Button {
                        showOverflowMenu = true
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 18, weight: .semibold))
                            .rotationEffect(.degrees(90))
                            .foregroundStyle(Color(hex: "#E3BEB6").opacity(0.75))
                            .frame(width: 32, height: 32)
                    }

                    Circle()
                        .fill(KodaColors.surfaceHighest)
                        .frame(width: 32, height: 32)
                        .overlay(
                            Text(authStore.currentUser.initial)
                                .font(KodaFont.semiBold(13))
                                .foregroundStyle(KodaColors.onSurface)
                        )
                        .overlay(
                            Circle().stroke(KodaColors.border, lineWidth: 1)
                        )
                }
            }
            .padding(.horizontal, KodaSpacing.pageMargin)
            .frame(height: 60)
            .background(KodaColors.backgroundMain)
            .overlay(alignment: .bottom) {
                Rectangle().fill(Color.white.opacity(0.04)).frame(height: 1)
            }

            // Scrollable content
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    // Greeting
                    VStack(alignment: .leading, spacing: 4) {
                        Text(greeting.salutation)
                            .font(KodaFont.medium(20))
                            .foregroundStyle(KodaColors.onSurface)

                        Text(greeting.subline)
                            .font(KodaFont.regular(14))
                            .foregroundStyle(KodaColors.onSurfaceVariant)
                    }

                    // Device Status Strip
                    DeviceStatusStrip(
                        connected: activeDevice != nil,
                        batteryLevel: activeDevice?.batteryLevel ?? 0,
                        onTap: {
                            if activeDevice == nil {
                                onOpenDeviceSettings()
                            } else {
                                toast.showInfo("\(activeDevice?.deviceName ?? "KODA") connected")
                            }
                        }
                    )

                    // Filter Pills
                    FilterPills(active: $filter)

                    // Cards List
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
                                .foregroundStyle(Color(hex: "#E3BEB6").opacity(0.25))
                            Text(errorMessage)
                                .font(KodaFont.medium(14))
                                .foregroundStyle(Color(hex: "#E3BEB6").opacity(0.45))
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
                        LazyVStack(spacing: 14) {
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

                    // Bottom clearance for floating tab bar
                    Color.clear.frame(height: 110)
                }
                .padding(.horizontal, KodaSpacing.pageMargin)
                .padding(.top, 22)
            }
            .refreshable {
                await loadData()
            }
        }
        .background(KodaColors.backgroundMain.ignoresSafeArea())
        .confirmationDialog("Meetings", isPresented: $showOverflowMenu, titleVisibility: .hidden) {
            Button("Refresh meetings") {
                Task { await loadData() }
            }
            Button("Manage KODA device") {
                onOpenDeviceSettings()
            }
            Button("Cancel", role: .cancel) {}
        }
        .task {
            await loadData()
        }
        .onAppear {
            if invalidation.consumeDirty() {
                Task { await loadData() }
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
                .foregroundStyle(Color(hex: "#E3BEB6").opacity(0.22))
            Text(message)
                .font(KodaFont.medium(14))
                .foregroundStyle(Color(hex: "#E3BEB6").opacity(0.42))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 52)
    }

    private func loadData() async {
        isLoading = true
        errorMessage = nil

        do {
            async let fetchedMeetings = meetingsService.getMeetings(filter: .all)
            async let fetchedDevice = try? devicesService.getActivePaired()
            meetings = try await fetchedMeetings
            activeDevice = (await fetchedDevice) ?? nil
        } catch {
            errorMessage = "Failed to load meetings."
            toast.showError(error.localizedDescription)
        }

        isLoading = false
    }
}
