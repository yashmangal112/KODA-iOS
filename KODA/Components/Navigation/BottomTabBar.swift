import SwiftUI

enum MainTab: Int, CaseIterable {
    case meetings = 0
    case record = 1
    case settings = 2
}

/// Custom frosted-glass bottom tab bar with floating orange Mic FAB —
/// mirrors `components/navigation/BottomTabBar.tsx`.
struct BottomTabBar: View {
    @Binding var selectedTab: MainTab

    var body: some View {
        ZStack(alignment: .top) {
            // Frosted surface bar
            HStack {
                tabButton(icon: "bubble.left.fill", tab: .meetings, label: "Meetings")
                Spacer()
                if selectedTab == .record {
                    inlineMicIndicator
                        .transition(.scale.combined(with: .opacity))
                } else {
                    Color.clear.frame(width: 64, height: 48)
                }
                Spacer()
                tabButton(icon: "slider.horizontal.3", tab: .settings, label: "Settings")
            }
            .padding(.horizontal, 32)
            .frame(height: KodaLayout.tabBarHeight)
            .background(.ultraThinMaterial)
            .background(KodaColors.backgroundMain.opacity(0.75))
            .overlay(alignment: .top) {
                Rectangle()
                    .fill(KodaColors.inactiveDot.opacity(0.22))
                    .frame(height: 1)
            }

            // Floating center mic FAB when not on Record tab
            if selectedTab != .record {
                Button {
                    Haptics.medium()
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.72)) {
                        selectedTab = .record
                    }
                } label: {
                    ZStack {
                        Circle()
                            .fill(KodaColors.brandOrange)
                            .frame(width: KodaLayout.recordButtonSize, height: KodaLayout.recordButtonSize)
                            .overlay(
                                Circle().stroke(Color.white.opacity(0.08), lineWidth: 1)
                            )
                            .shadow(color: KodaColors.primaryPeach.opacity(0.32), radius: 16, y: 6)

                        Image(systemName: "mic.fill")
                            .font(.system(size: 26, weight: .semibold))
                            .foregroundStyle(KodaColors.orangeDark)
                    }
                }
                .buttonStyle(KodaPressStyle(pressedScale: 0.92))
                .offset(y: -26)
                .transition(.scale(scale: 0.65).combined(with: .opacity))
                .accessibilityLabel("Record")
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.78), value: selectedTab)
    }

    private func tabButton(icon: String, tab: MainTab, label: String) -> some View {
        let isActive = selectedTab == tab
        return Button {
            guard selectedTab != tab else { return }
            Haptics.selection()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                selectedTab = tab
            }
        } label: {
            Image(systemName: icon)
                .font(.system(size: 23, weight: isActive ? .semibold : .regular))
                .foregroundStyle(isActive ? KodaColors.primaryPeach : Color(hex: "#FADBD4").opacity(0.65))
                .frame(width: 52, height: 52)
                .scaleEffect(isActive ? 1.06 : 1.0)
        }
        .buttonStyle(KodaPressStyle(pressedScale: 0.92))
        .accessibilityLabel(label)
    }

    private var inlineMicIndicator: some View {
        VStack(spacing: 5) {
            Image(systemName: "mic.fill")
                .font(.system(size: 26, weight: .semibold))
                .foregroundStyle(KodaColors.brandOrange)
            Circle()
                .fill(KodaColors.brandOrange)
                .frame(width: 4, height: 4)
        }
        .frame(width: 64, height: 48)
    }
}
