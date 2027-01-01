import SwiftUI

/// Settings screen — mirrors `app/(main)/(tabs)/settings.tsx`.
struct SettingsView: View {
    @Environment(AppRouter.self) private var router
    @Environment(AuthStore.self) private var authStore
    @Environment(ToastManager.self) private var toast

    var openDiscoveryOnAppear: Bool = false
    var onDiscoveryOpened: (() -> Void)? = nil

    @State private var connectedDevice: KodaDevice?
    @State private var isLoadingDevice = true
    @State private var discoverySheetVisible = false
    @State private var resetModalVisible = false
    @State private var signOutModalVisible = false

    @State private var apps: [AppIntegration] = MockData.initialIntegrations
    @State private var pendingDisconnectApp: AppIntegration?

    @State private var autoActionItems = SessionStorage.shared.autoActionItems
    @State private var autoSpeakerNames = SessionStorage.shared.autoSpeakerNames
    @State private var showOverflowMenu = false

    private let devicesService = DevicesService()

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                // Top App Bar
                HStack {
                    HStack(spacing: 12) {
                        Circle()
                            .fill(KodaColors.surfaceHighest)
                            .frame(width: 32, height: 32)
                            .overlay(
                                Text(authStore.currentUser.initial)
                                    .font(KodaFont.bold(13))
                                    .foregroundStyle(KodaColors.onSurface)
                            )
                            .overlay(Circle().stroke(KodaColors.border, lineWidth: 1))

                        Text("KODA")
                            .font(KodaFont.bold(20))
                            .kerning(0.5)
                            .foregroundStyle(KodaColors.primaryPeach)
                    }

                    Spacer()

                    Button {
                        showOverflowMenu = true
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 18, weight: .semibold))
                            .rotationEffect(.degrees(90))
                            .foregroundStyle(KodaColors.primaryPeach)
                            .frame(width: 32, height: 32)
                    }
                }
                .padding(.horizontal, KodaSpacing.pageMargin)
                .frame(height: 60)
                .background(KodaColors.background)
                .overlay(alignment: .bottom) {
                    Rectangle().fill(Color.white.opacity(0.05)).frame(height: 1)
                }

                // Content
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 28) {
                        // My Device
                        MyDeviceSection(
                            connectedDevice: connectedDevice,
                            isLoading: isLoadingDevice,
                            onFindDevice: { discoverySheetVisible = true },
                            onRequestReset: { resetModalVisible = true }
                        )

                        // Connected Apps
                        settingsSection(title: "CONNECTED APPS") {
                            glassCard {
                                ForEach(Array(apps.enumerated()), id: \.element.id) { index, app in
                                    if index > 0 {
                                        Rectangle()
                                            .fill(KodaColors.navBorder)
                                            .frame(height: 1)
                                            .padding(.horizontal, 16)
                                    }
                                    ConnectedAppRow(
                                        app: app,
                                        onConnect: { id in
                                            if let idx = apps.firstIndex(where: { $0.id == id }) {
                                                withAnimation { apps[idx].connected = true }
                                                toast.showSuccess("\(apps[idx].label) connected (Mock)")
                                            }
                                        },
                                        onDisconnect: { id in
                                            pendingDisconnectApp = apps.first { $0.id == id }
                                        }
                                    )
                                }
                            }
                        }

                        // Preferences
                        settingsSection(title: "PREFERENCES") {
                            glassCard {
                                SettingsToggleRow(
                                    label: "Auto-create action items",
                                    isOn: $autoActionItems
                                )
                                Rectangle()
                                    .fill(KodaColors.navBorder)
                                    .frame(height: 1)
                                    .padding(.horizontal, 16)
                                SettingsToggleRow(
                                    label: "Auto-detect speaker names",
                                    isOn: $autoSpeakerNames
                                )
                            }
                        }

                        // Account
                        settingsSection(title: "ACCOUNT") {
                            glassCard {
                                HStack(spacing: 14) {
                                    Circle()
                                        .fill(KodaColors.surfaceHighest)
                                        .frame(width: 48, height: 48)
                                        .overlay(
                                            Text(authStore.currentUser.initial)
                                                .font(KodaFont.bold(18))
                                                .foregroundStyle(KodaColors.onSurface)
                                        )
                                        .overlay(Circle().stroke(KodaColors.border, lineWidth: 1))

                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(authStore.currentUser.name)
                                            .font(KodaFont.medium(17))
                                            .foregroundStyle(KodaColors.onSurface)
                                        Text(authStore.currentUser.email)
                                            .font(KodaFont.regular(13))
                                            .foregroundStyle(KodaColors.onSurfaceVariantSoft)
                                    }

                                    Spacer()

                                    Button {
                                        signOutModalVisible = true
                                    } label: {
                                        Text("SIGN OUT")
                                            .font(KodaFont.semiBold(11))
                                            .kerning(0.8)
                                            .foregroundStyle(KodaColors.errorSoft)
                                    }
                                }
                                .padding(16)
                            }
                        }

                        Color.clear.frame(height: 110)
                    }
                    .padding(.horizontal, KodaSpacing.pageMargin)
                    .padding(.top, 26)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .scrollBounceBehavior(.always)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(KodaColors.backgroundMain.ignoresSafeArea())

            WarningModal(
                isPresented: $resetModalVisible,
                icon: "link.badge.plus",
                iconColor: Color(red: 0.99, green: 0.32, blue: 0.32),
                title: "Reset device?",
                bodyText: "This will unpair your KODA device. You can pair it again anytime.",
                confirmLabel: "Reset"
            ) {
                guard let device = connectedDevice else { return }
                try await devicesService.resetDevice(deviceId: device.deviceId)
                await refreshDevice()
                toast.showSuccess("Device unpaired")
            }

            WarningModal(
                isPresented: $signOutModalVisible,
                icon: "rectangle.portrait.and.arrow.right",
                title: "Sign out?",
                bodyText: "You will need to sign back in to access your meetings.",
                confirmLabel: "Sign out"
            ) {
                authStore.signOut()
                router.replace(with: .login)
            }
        }
        .sheet(isPresented: $discoverySheetVisible) {
            DeviceDiscoverySheet {
                await refreshDevice()
            }
        }
        .alert(
            "Disconnect app",
            isPresented: Binding(
                get: { pendingDisconnectApp != nil },
                set: { if !$0 { pendingDisconnectApp = nil } }
            ),
            presenting: pendingDisconnectApp
        ) { app in
            Button("Cancel", role: .cancel) {}
            Button("Disconnect", role: .destructive) {
                if let idx = apps.firstIndex(where: { $0.id == app.id }) {
                    withAnimation { apps[idx].connected = false }
                    toast.showInfo("\(app.label) disconnected")
                }
            }
        } message: { app in
            Text("Remove \(app.label) integration?")
        }
        .confirmationDialog("KODA", isPresented: $showOverflowMenu, titleVisibility: .hidden) {
            Button("About KODA v1.0.0") {
                toast.showInfo("KODA iOS Companion · Phase 1 (Mock Data)")
            }
            Button("Cancel", role: .cancel) {}
        }
        .onChange(of: autoActionItems) { _, newValue in
            SessionStorage.shared.autoActionItems = newValue
        }
        .onChange(of: autoSpeakerNames) { _, newValue in
            SessionStorage.shared.autoSpeakerNames = newValue
        }
        .task {
            await refreshDevice()
            if openDiscoveryOnAppear {
                discoverySheetVisible = true
                onDiscoveryOpened?()
            }
        }
    }

    private func settingsSection<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(KodaFont.semiBold(11))
                .kerning(1.8)
                .foregroundStyle(Color(hex: "#E3BEB6"))
            content()
        }
    }

    private func glassCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: 0, content: content)
            .background(KodaColors.surface)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(KodaColors.border, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func refreshDevice() async {
        isLoadingDevice = true
        connectedDevice = (try? await devicesService.getActivePaired()) ?? nil
        isLoadingDevice = false
    }
}
