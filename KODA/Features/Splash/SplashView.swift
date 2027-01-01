import SwiftUI

/// Animated Splash screen — mirrors `app/splash.tsx`.
struct SplashView: View {
    @Environment(AppRouter.self) private var router
    @State private var wordmarkVisible = false

    var body: some View {
        ZStack {
            CinematicBackground()

            VStack(spacing: KodaSpacing.stackXl) {
                // Focal ripples + large wordmark
                ZStack {
                    SplashRippleRings(ringSize: KodaSplashTiming.focalSize)
                    KodaWordmark(scale: 1.25)
                }
                .frame(width: KodaSplashTiming.focalSize, height: KodaSplashTiming.focalSize)

                // Secondary fade-in wordmark + geometric loader
                VStack(spacing: KodaSpacing.md) {
                    KodaWordmark(kodColor: KodaColors.onSurface)
                    KodaGeometricLoader()
                }
                .opacity(wordmarkVisible ? 1 : 0)
                .offset(y: wordmarkVisible ? 0 : 12)
            }
            .padding(.horizontal, KodaSpacing.pageMargin)

            VStack {
                Spacer()
                SplashFooter()
                    .padding(.bottom, KodaSpacing.pageMargin)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: KodaSplashTiming.fadeInUpDuration)) {
                wordmarkVisible = true
            }
        }
        .task {
            let start = Date()
            let nextRoute = await router.resolvePostSplashRoute()
            let elapsed = Date().timeIntervalSince(start)
            let remaining = max(0, KodaSplashTiming.minReadyDuration - elapsed)
            if remaining > 0 {
                try? await Task.sleep(nanoseconds: UInt64(remaining * 1_000_000_000))
            }
            router.replace(with: nextRoute)
        }
    }
}
