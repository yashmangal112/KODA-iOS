import SwiftUI
import Combine

/// Expanding ripple rings used on Splash & Onboarding 5D.
struct SplashRippleRings: View {
    var ringSize: CGFloat = KodaSplashTiming.focalSize
    var maxScale: CGFloat = 2.0
    var peakOpacity: Double = 0.18
    var lineWidth: CGFloat = 2.0

    var body: some View {
        ZStack {
            ForEach(0..<3, id: \.self) { index in
                SingleRippleRing(
                    size: ringSize,
                    delay: Double(index) * 1.0,
                    maxScale: maxScale,
                    peakOpacity: peakOpacity,
                    lineWidth: lineWidth
                )
            }
        }
        .allowsHitTesting(false)
    }
}

private struct SingleRippleRing: View {
    let size: CGFloat
    let delay: TimeInterval
    let maxScale: CGFloat
    let peakOpacity: Double
    let lineWidth: CGFloat

    @State private var animate = false

    var body: some View {
        Circle()
            .stroke(KodaColors.brandOrange.opacity(0.55), lineWidth: lineWidth)
            .frame(width: size, height: size)
            .scaleEffect(animate ? maxScale : 0.8)
            .opacity(animate ? 0.0 : peakOpacity)
            .onAppear {
                withAnimation(
                    .timingCurve(0, 0.2, 0.8, 1, duration: KodaSplashTiming.rippleDuration)
                        .repeatForever(autoreverses: false)
                        .delay(delay)
                ) {
                    animate = true
                }
            }
    }
}

/// Animated bottom status footer on Splash screen — mirrors `components/splash/SplashFooter.tsx`.
struct SplashFooter: View {
    private let statuses = [
        "INITIALIZING SECURE CONNECTION",
        "HANDSHAKING HARDWARE MODULE",
        "DECRYPTING KERNEL ASSETS",
        "ESTABLISHING SYNC PROTOCOL"
    ]

    @State private var index = 0
    @State private var textVisible = false
    @State private var dotDim = false

    private let timer = Timer.publish(every: KodaSplashTiming.statusInterval, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: KodaSpacing.sm) {
            Circle()
                .fill(KodaColors.brandOrange)
                .frame(width: 4, height: 4)
                .opacity(dotDim ? 0.35 : 1.0)
                .padding(.bottom, KodaSpacing.sm)

            Text(statuses[index])
                .font(KodaFont.medium(11))
                .kerning(3)
                .foregroundStyle(KodaColors.onSurface)
                .multilineTextAlignment(.center)
                .opacity(textVisible ? 1 : 0)

            Text("SYSTEM v2.4.0-STABLE // ENCRYPTED")
                .font(KodaFont.regular(10))
                .foregroundStyle(Color(hex: "#E3BEB6").opacity(0.4))
                .multilineTextAlignment(.center)
        }
        .opacity(0.65)
        .padding(.horizontal, KodaSpacing.pageMargin)
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) {
                textVisible = true
            }
            withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                dotDim = true
            }
        }
        .onReceive(timer) { _ in
            withAnimation(.easeInOut(duration: 0.35)) {
                textVisible = false
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.38) {
                index = (index + 1) % statuses.count
                withAnimation(.easeInOut(duration: 0.35)) {
                    textVisible = true
                }
            }
        }
    }
}
