import SwiftUI

enum MainTab: Int, CaseIterable {
    case meetings = 0
    case record = 1
    case settings = 2
}

/// Custom frosted-glass bottom tab bar matching the KODA Home HTML sheet:
/// - Left: Speech bubble icon with inner text lines (`#FFB4A4` active)
/// - Center: Smooth `#FF5C3A` floating mic FAB with white icon + 2 soft ripple rings
/// - Right: Dual slider settings icon (`#FFB4A4` active)
struct BottomTabBar: View {
    @Binding var selectedTab: MainTab
    @State private var rippleOne = false
    @State private var rippleTwo = false

    var body: some View {
        ZStack(alignment: .top) {
            // Soft bottom fade gradient behind the nav bar
            LinearGradient(
                colors: [
                    KodaColors.backgroundMain.opacity(0.0),
                    KodaColors.backgroundMain.opacity(0.95)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 60)
            .offset(y: -60)
            .allowsHitTesting(false)

            // Frosted surface bar
            HStack {
                meetingsTabButton
                Spacer()
                if selectedTab == .record {
                    inlineMicIndicator
                        .transition(.scale.combined(with: .opacity))
                } else {
                    Color.clear.frame(width: 64, height: 48)
                }
                Spacer()
                settingsTabButton
            }
            .padding(.horizontal, 42)
            .frame(height: KodaLayout.tabBarHeight)
            .background(.ultraThinMaterial)
            .background(Color(hex: "#18181A").opacity(0.86))
            .overlay(alignment: .top) {
                Rectangle()
                    .fill(KodaColors.navBorder)
                    .frame(height: 1)
            }

            // Floating center mic FAB when not on Record tab
            if selectedTab != .record {
                Button {
                    Haptics.medium()
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.74)) {
                        selectedTab = .record
                    }
                } label: {
                    ZStack {
                        // Two soft expanding orange ripple rings
                        Circle()
                            .stroke(KodaColors.brandOrange.opacity(0.55), lineWidth: 1.5)
                            .frame(width: KodaLayout.recordButtonSize, height: KodaLayout.recordButtonSize)
                            .scaleEffect(rippleOne ? 1.42 : 1.0)
                            .opacity(rippleOne ? 0.0 : 0.6)

                        Circle()
                            .stroke(KodaColors.brandOrange.opacity(0.55), lineWidth: 1.5)
                            .frame(width: KodaLayout.recordButtonSize, height: KodaLayout.recordButtonSize)
                            .scaleEffect(rippleTwo ? 1.42 : 1.0)
                            .opacity(rippleTwo ? 0.0 : 0.6)

                        // Smooth orange FAB circle with crisp WHITE mic icon
                        Circle()
                            .fill(KodaColors.orangeGradient)
                            .frame(width: KodaLayout.recordButtonSize, height: KodaLayout.recordButtonSize)
                            .shadow(color: KodaColors.brandOrange.opacity(0.42), radius: 16, y: 6)

                        KodaMicIcon()
                            .frame(width: 24, height: 24)
                    }
                }
                .buttonStyle(KodaPressStyle(pressedScale: 0.92))
                .offset(y: -24)
                .transition(.scale(scale: 0.65).combined(with: .opacity))
                .accessibilityLabel("Record")
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.78), value: selectedTab)
        .onAppear {
            withAnimation(.easeOut(duration: 2.8).repeatForever(autoreverses: false)) {
                rippleOne = true
            }
            withAnimation(.easeOut(duration: 2.8).repeatForever(autoreverses: false).delay(1.4)) {
                rippleTwo = true
            }
        }
    }

    private var meetingsTabButton: some View {
        let isActive = selectedTab == .meetings
        let tint = isActive ? KodaColors.primaryPeach : KodaColors.muted.opacity(0.55)
        return Button {
            guard selectedTab != .meetings else { return }
            Haptics.selection()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                selectedTab = .meetings
            }
        } label: {
            KodaChatBubbleIcon(fillColor: tint, cutoutColor: Color(hex: "#18181A"))
                .frame(width: 26, height: 26)
                .frame(width: 52, height: 48)
                .scaleEffect(isActive ? 1.04 : 1.0)
        }
        .buttonStyle(KodaPressStyle(pressedScale: 0.92))
        .accessibilityLabel("Meetings")
    }

    private var settingsTabButton: some View {
        let isActive = selectedTab == .settings
        let tint = isActive ? KodaColors.primaryPeach : KodaColors.muted.opacity(0.55)
        return Button {
            guard selectedTab != .settings else { return }
            Haptics.selection()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                selectedTab = .settings
            }
        } label: {
            KodaSlidersIcon(strokeColor: tint)
                .frame(width: 26, height: 26)
                .frame(width: 52, height: 48)
                .scaleEffect(isActive ? 1.04 : 1.0)
        }
        .buttonStyle(KodaPressStyle(pressedScale: 0.92))
        .accessibilityLabel("Settings")
    }

    private var inlineMicIndicator: some View {
        VStack(spacing: 5) {
            KodaMicIcon(color: KodaColors.brandOrange)
                .frame(width: 26, height: 26)
            Circle()
                .fill(KodaColors.brandOrange)
                .frame(width: 4, height: 4)
        }
        .frame(width: 64, height: 48)
    }
}

// MARK: - Exact Vector Icons matching the HTML Reference Sheet

/// Speech bubble with two horizontal inner bars (viewBox 24x24).
private struct KodaChatBubbleIcon: View {
    let fillColor: Color
    let cutoutColor: Color

    var body: some View {
        GeometryReader { geo in
            let s = min(geo.size.width, geo.size.height) / 24.0
            ZStack {
                Path { p in
                    p.move(to: CGPoint(x: 4*s, y: 4*s))
                    p.addLine(to: CGPoint(x: 20*s, y: 4*s))
                    p.addQuadCurve(to: CGPoint(x: 22*s, y: 6*s), control: CGPoint(x: 22*s, y: 4*s))
                    p.addLine(to: CGPoint(x: 22*s, y: 16*s))
                    p.addQuadCurve(to: CGPoint(x: 20*s, y: 18*s), control: CGPoint(x: 22*s, y: 18*s))
                    p.addLine(to: CGPoint(x: 9*s, y: 18*s))
                    p.addLine(to: CGPoint(x: 4*s, y: 22*s))
                    p.addLine(to: CGPoint(x: 4*s, y: 6*s))
                    p.addQuadCurve(to: CGPoint(x: 4*s, y: 4*s), control: CGPoint(x: 4*s, y: 4*s))
                    p.closeSubpath()
                }
                .fill(fillColor)

                Path { p in
                    p.move(to: CGPoint(x: 8*s, y: 9*s))
                    p.addLine(to: CGPoint(x: 16*s, y: 9*s))
                    p.move(to: CGPoint(x: 8*s, y: 13*s))
                    p.addLine(to: CGPoint(x: 13*s, y: 13*s))
                }
                .stroke(cutoutColor, style: StrokeStyle(lineWidth: 1.9*s, lineCap: .round))
            }
        }
    }
}

/// Crisp vector microphone (viewBox 24x24).
private struct KodaMicIcon: View {
    var color: Color = .white

    var body: some View {
        GeometryReader { geo in
            let s = min(geo.size.width, geo.size.height) / 24.0
            ZStack {
                RoundedRectangle(cornerRadius: 3*s)
                    .fill(color)
                    .frame(width: 6*s, height: 12*s)
                    .position(x: 12*s, y: 8.5*s)

                Path { p in
                    p.addArc(
                        center: CGPoint(x: 12*s, y: 11*s),
                        radius: 7*s,
                        startAngle: .degrees(0),
                        endAngle: .degrees(180),
                        clockwise: false
                    )
                    p.move(to: CGPoint(x: 12*s, y: 18*s))
                    p.addLine(to: CGPoint(x: 12*s, y: 21.5*s))
                }
                .stroke(color, style: StrokeStyle(lineWidth: 2.2*s, lineCap: .round))
            }
        }
    }
}

/// Dual horizontal sliders with hollow circular knobs (viewBox 24x24).
private struct KodaSlidersIcon: View {
    let strokeColor: Color

    var body: some View {
        GeometryReader { geo in
            let s = min(geo.size.width, geo.size.height) / 24.0
            ZStack {
                Path { p in
                    p.move(to: CGPoint(x: 4*s, y: 7*s))
                    p.addLine(to: CGPoint(x: 13*s, y: 7*s))
                    p.move(to: CGPoint(x: 17*s, y: 7*s))
                    p.addLine(to: CGPoint(x: 20*s, y: 7*s))
                    p.move(to: CGPoint(x: 4*s, y: 17*s))
                    p.addLine(to: CGPoint(x: 7*s, y: 17*s))
                    p.move(to: CGPoint(x: 11*s, y: 17*s))
                    p.addLine(to: CGPoint(x: 20*s, y: 17*s))
                }
                .stroke(strokeColor, style: StrokeStyle(lineWidth: 2.2*s, lineCap: .round))

                Circle()
                    .stroke(strokeColor, lineWidth: 2.0*s)
                    .frame(width: 4*s, height: 4*s)
                    .position(x: 15*s, y: 7*s)

                Circle()
                    .stroke(strokeColor, lineWidth: 2.0*s)
                    .frame(width: 4*s, height: 4*s)
                    .position(x: 9*s, y: 17*s)
            }
        }
    }
}
