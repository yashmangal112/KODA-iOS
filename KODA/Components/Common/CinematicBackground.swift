import SwiftUI

/// Dual breathing radial orange ambient glow — mirrors `components/CinematicBackground.tsx`.
struct CinematicBackground: View {
    @State private var primaryExpanded = false
    @State private var secondaryExpanded = false

    var body: some View {
        ZStack {
            KodaColors.background.ignoresSafeArea()

            // Primary glow
            RadialGradient(
                colors: [
                    KodaColors.brandOrange.opacity(primaryExpanded ? 0.18 : 0.08),
                    KodaColors.brandOrange.opacity(0.0)
                ],
                center: .center,
                startRadius: 10,
                endRadius: 210
            )
            .frame(width: 420, height: 420)
            .scaleEffect(primaryExpanded ? 1.2 : 1.0)
            .allowsHitTesting(false)

            // Secondary wider glow
            RadialGradient(
                colors: [
                    KodaColors.brandOrange.opacity(secondaryExpanded ? 0.12 : 0.04),
                    KodaColors.brandOrange.opacity(0.0)
                ],
                center: .center,
                startRadius: 20,
                endRadius: 350
            )
            .frame(width: 700, height: 700)
            .scaleEffect(secondaryExpanded ? 1.45 : 1.0)
            .allowsHitTesting(false)
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true)) {
                primaryExpanded = true
            }
            withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true).delay(1.8)) {
                secondaryExpanded = true
            }
        }
    }
}
