import SwiftUI

/// Dual breathing radial orange ambient glow — properly constrained via
/// `GeometryReader` + `.clipped()` + `.allowsHitTesting(false)` so it NEVER
/// expands a parent `ZStack` beyond screen bounds or blocks vertical scrolling.
struct CinematicBackground: View {
    @State private var primaryExpanded = false
    @State private var secondaryExpanded = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                KodaColors.background

                // Primary glow
                RadialGradient(
                    colors: [
                        KodaColors.brandOrange.opacity(primaryExpanded ? 0.16 : 0.08),
                        KodaColors.brandOrange.opacity(0.0)
                    ],
                    center: .center,
                    startRadius: 10,
                    endRadius: 200
                )
                .frame(width: 400, height: 400)
                .scaleEffect(primaryExpanded ? 1.18 : 1.0)

                // Secondary wider glow
                RadialGradient(
                    colors: [
                        KodaColors.brandOrange.opacity(secondaryExpanded ? 0.10 : 0.04),
                        KodaColors.brandOrange.opacity(0.0)
                    ],
                    center: .center,
                    startRadius: 20,
                    endRadius: 320
                )
                .frame(width: 640, height: 640)
                .scaleEffect(secondaryExpanded ? 1.35 : 1.0)
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .clipped()
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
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
