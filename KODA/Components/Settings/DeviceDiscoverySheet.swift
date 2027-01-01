import SwiftUI

/// Bottom sheet for BLE / nearby KODA device discovery & pairing —
/// mirrors `components/settings/DeviceDiscoverySheet.tsx`.
@MainActor
struct DeviceDiscoverySheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(ToastManager.self) private var toast

    let onPaired: () async -> Void

    @State private var devices: [KodaDevice] = []
    @State private var nearby: [KodaDevice] = []
    @State private var isLoading = true
    @State private var refreshRotation: Double = 0
    @State private var radarFloat = false

    private let devicesService = DevicesService()

    private var previousDevices: [KodaDevice] {
        devices.filter { !$0.isCurrentlyPaired }
    }

    private var nearbyDevices: [KodaDevice] {
        let prevIds = Set(previousDevices.map(\.id))
        return nearby.filter { !prevIds.contains($0.id) }
    }

    var body: some View {
        ZStack {
            KodaColors.card.ignoresSafeArea()

            VStack(spacing: 0) {
                // Drag handle
                Capsule()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 40, height: 5)
                    .padding(.top, 12)
                    .padding(.bottom, 10)

                // Header
                HStack {
                    Text("Connect a Device")
                        .font(KodaFont.bold(20))
                        .foregroundStyle(KodaColors.onSurface)

                    Spacer()

                    Button {
                        Haptics.light()
                        withAnimation(.easeOut(duration: 0.75)) {
                            refreshRotation += 360
                        }
                        Task { await loadAll() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(KodaColors.onSurface)
                            .rotationEffect(.degrees(refreshRotation))
                            .frame(width: 40, height: 40)
                            .background(Color.white.opacity(0.05))
                            .overlay(
                                Circle().stroke(KodaColors.brandOrange.opacity(0.25), lineWidth: 1)
                            )
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 16)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 26) {
                        // Previously Connected
                        deviceSection(title: "PREVIOUSLY CONNECTED", isEmpty: previousDevices.isEmpty, emptyText: "No previously connected devices") {
                            ForEach(previousDevices) { device in
                                DeviceDiscoveryRow(
                                    name: device.deviceName,
                                    subtitle: "Last paired \(device.lastSeenLabel)",
                                    battery: device.batteryLevel,
                                    signalColor: nil,
                                    buttonLabel: "Reconnect",
                                    variant: .outlined
                                ) {
                                    try await pair(device)
                                } onConnected: {
                                    Task {
                                        await onPaired()
                                        dismiss()
                                    }
                                }
                            }
                        }

                        // Available Nearby
                        deviceSection(title: "AVAILABLE NEARBY", isEmpty: nearbyDevices.isEmpty, emptyText: "No devices found nearby") {
                            ForEach(nearbyDevices) { device in
                                DeviceDiscoveryRow(
                                    name: device.deviceName,
                                    subtitle: device.distanceLabel,
                                    battery: nil,
                                    signalColor: device.signalStrength.color,
                                    buttonLabel: "Connect",
                                    variant: .filled
                                ) {
                                    try await pair(device)
                                } onConnected: {
                                    Task {
                                        await onPaired()
                                        dismiss()
                                    }
                                }
                            }
                        }

                        // Radar scanning visual
                        HStack {
                            Spacer()
                            ZStack {
                                SplashRippleRings(ringSize: 72, maxScale: 1.9, peakOpacity: 0.45, lineWidth: 1.2)
                                Image(systemName: "dot.radiowaves.left.and.right")
                                    .font(.system(size: 32, weight: .light))
                                    .foregroundStyle(KodaColors.brandOrange)
                                    .offset(y: radarFloat ? -5 : 0)
                            }
                            .frame(width: 110, height: 110)
                            Spacer()
                        }
                        .padding(.vertical, 8)

                        // Footer hint
                        VStack(spacing: 12) {
                            Rectangle()
                                .fill(Color.white.opacity(0.06))
                                .frame(height: 1)
                            Text("Make sure your KODA device is powered on and within 10 metres")
                                .font(KodaFont.regular(12))
                                .foregroundStyle(Color(hex: "#E3BEB6").opacity(0.7))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 12)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 36)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .scrollBounceBehavior(.always)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .presentationDetents([.fraction(0.86)])
        .presentationDragIndicator(.hidden)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                radarFloat = true
            }
        }
        .task {
            await loadAll()
        }
    }

    private func deviceSection<Content: View>(
        title: String,
        isEmpty: Bool,
        emptyText: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(KodaFont.semiBold(11))
                .kerning(1.5)
                .foregroundStyle(Color(hex: "#E3BEB6"))

            if isLoading {
                HStack {
                    Spacer()
                    ProgressView().tint(KodaColors.brandOrange)
                    Spacer()
                }
                .padding(.vertical, 16)
            } else if isEmpty {
                Text(emptyText)
                    .font(KodaFont.regular(13))
                    .foregroundStyle(Color.white.opacity(0.35))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
            } else {
                VStack(spacing: 10) {
                    content()
                }
            }
        }
    }

    private func loadAll() async {
        isLoading = true
        async let fetchedDevices = try? devicesService.listDevices()
        async let fetchedNearby = try? devicesService.getNearbyDevices()
        devices = await fetchedDevices ?? []
        nearby = await fetchedNearby ?? []
        isLoading = false
    }

    private func pair(_ device: KodaDevice) async throws {
        try await devicesService.pairDevice(token: device.deviceToken, label: device.deviceName)
        toast.showSuccess("Device Paired")
    }
}

@MainActor
private struct DeviceDiscoveryRow: View {
    enum Variant {
        case filled
        case outlined
    }

    enum ConnectState {
        case idle
        case connecting
        case connected
    }

    let name: String
    let subtitle: String
    let battery: Int?
    let signalColor: Color?
    let buttonLabel: String
    let variant: Variant
    let onConnect: () async throws -> Void
    let onConnected: () -> Void

    @State private var state: ConnectState = .idle
    @State private var rippleScale: CGFloat = 0.01
    @State private var rippleOpacity: Double = 0

    var body: some View {
        ZStack {
            // White ripple burst on successful pair
            Circle()
                .fill(Color.white)
                .frame(width: 340, height: 340)
                .scaleEffect(rippleScale)
                .opacity(rippleOpacity)
                .allowsHitTesting(false)

            HStack(spacing: 12) {
                HStack(spacing: 12) {
                    if let signalColor {
                        Circle()
                            .fill(signalColor)
                            .frame(width: 8, height: 8)
                    }

                    VStack(alignment: .leading, spacing: 3) {
                        Text(name)
                            .font(KodaFont.bold(15))
                            .foregroundStyle(KodaColors.onSurface)

                        HStack(spacing: 6) {
                            Text(subtitle)
                                .font(KodaFont.regular(12))
                                .foregroundStyle(Color(hex: "#E3BEB6").opacity(0.75))

                            if let battery {
                                Text("•")
                                    .foregroundStyle(Color(hex: "#E3BEB6").opacity(0.45))
                                Image(systemName: "battery.75")
                                    .font(.system(size: 11))
                                    .foregroundStyle(KodaColors.onSurfaceVariant)
                                Text("\(battery)%")
                                    .font(KodaFont.regular(11))
                                    .foregroundStyle(KodaColors.onSurfaceVariant)
                            }
                        }
                    }
                }

                Spacer(minLength: 8)

                Button {
                    guard state == .idle else { return }
                    Task { await triggerConnect() }
                } label: {
                    Group {
                        switch state {
                        case .idle:
                            Text(buttonLabel)
                                .font(KodaFont.bold(13))
                                .foregroundStyle(variant == .outlined ? KodaColors.brandOrange : Color(hex: "#3E0500"))
                        case .connecting:
                            ProgressView()
                                .tint(variant == .outlined ? KodaColors.brandOrange : Color(hex: "#3E0500"))
                        case .connected:
                            Text("Connected ✓")
                                .font(KodaFont.bold(12))
                                .foregroundStyle(KodaColors.teal)
                        }
                    }
                    .frame(width: state == .connecting ? 44 : 102, height: 36)
                    .background(buttonBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(buttonBorder, lineWidth: state == .connected || variant == .outlined ? 1 : 0)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                .disabled(state != .idle)
                .animation(.spring(response: 0.28, dampingFraction: 0.78), value: state)
            }
            .padding(16)
        }
        .background(KodaColors.surface)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(KodaColors.border, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var buttonBackground: Color {
        if state == .connected { return KodaColors.teal.opacity(0.14) }
        return variant == .filled ? KodaColors.primaryPeach : .clear
    }

    private var buttonBorder: Color {
        if state == .connected { return KodaColors.teal }
        return variant == .outlined ? KodaColors.brandOrange : .clear
    }

    private func triggerConnect() async {
        Haptics.light()
        state = .connecting
        do {
            try await onConnect()
            Haptics.success()
            state = .connected

            rippleScale = 0.01
            rippleOpacity = 0.38
            withAnimation(.easeOut(duration: 0.6)) {
                rippleScale = 1.2
                rippleOpacity = 0
            }

            try? await Task.sleep(nanoseconds: 900_000_000)
            onConnected()
        } catch {
            Haptics.error()
            state = .idle
        }
    }
}
