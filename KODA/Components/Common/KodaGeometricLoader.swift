import SwiftUI

/// Rotating geometric arc spinner — mirrors `components/KodaGeometricLoader.tsx`.
struct KodaGeometricLoader: View {
    var size: CGFloat = KodaSplashTiming.loaderSize
    @State private var isRotating = false

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.10), lineWidth: 1.0)

            Circle()
                .trim(from: 0, to: 0.25)
                .stroke(
                    KodaColors.brandOrange,
                    style: StrokeStyle(lineWidth: 2.2, lineCap: .round)
                )
                .rotationEffect(.degrees(isRotating ? 360 : 0))
                .animation(
                    .linear(duration: KodaSplashTiming.loaderDuration)
                        .repeatForever(autoreverses: false),
                    value: isRotating
                )
        }
        .frame(width: size, height: size)
        .onAppear {
            isRotating = true
        }
    }
}
