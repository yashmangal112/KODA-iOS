import SwiftUI

/// Main authenticated shell containing the 3-tab view (Meetings · Record · Settings)
/// and navigation stack for `MeetingDetailView`.
struct MainTabView: View {
    @State private var selectedTab: MainTab = .meetings
    @State private var navigationPath: [Meeting] = []
    @State private var shouldOpenDeviceDiscovery = false

    var body: some View {
        NavigationStack(path: $navigationPath) {
            ZStack(alignment: .bottom) {
                Group {
                    switch selectedTab {
                    case .meetings:
                        MeetingsHomeView(
                            onOpenMeeting: { meeting in
                                navigationPath.append(meeting)
                            },
                            onOpenDeviceSettings: {
                                shouldOpenDeviceDiscovery = true
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.78)) {
                                    selectedTab = .settings
                                }
                            }
                        )
                    case .record:
                        RecordView()
                    case .settings:
                        SettingsView(
                            openDiscoveryOnAppear: shouldOpenDeviceDiscovery,
                            onDiscoveryOpened: {
                                shouldOpenDeviceDiscovery = false
                            }
                        )
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                BottomTabBar(selectedTab: $selectedTab)
            }
            .ignoresSafeArea(.keyboard, edges: .bottom)
            .navigationBarHidden(true)
            .navigationDestination(for: Meeting.self) { meeting in
                MeetingDetailView(meeting: meeting) {
                    if !navigationPath.isEmpty {
                        navigationPath.removeLast()
                    }
                }
                .navigationBarHidden(true)
            }
        }
    }
}
