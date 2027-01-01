import SwiftUI

/// Onboarding 5D — "KODA is ready." completion screen.
/// Mirrors `app/(auth)/onboarding-5d.tsx`.
struct OnboardingReadyView: View {
    @Environment(AppRouter.self) private var router
    @State private var pulse = false

    var body: some View {
        ZStack {
            KodaColors.background.ignoresSafeArea()

            VStack {
                Spacer()

                VStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(KodaColors.brandOrange.opacity(0.18))
                            .frame(width: 140, height: 140)
                            .blur(radius: 36)

                        SplashRippleRings(ringSize: 96, maxScale: 2.5, peakOpacity: 0.4, lineWidth: 1)

                        KodaWordmark(kodColor: KodaColors.onSurface)
                            .scaleEffect(pulse ? 1.05 : 1.0)
                            .opacity(pulse ? 1.0 : 0.85)
                    }
                    .frame(width: 180, height: 180)
                    .padding(.bottom, 12)

                    Text("KODA is ready.")
                        .font(KodaFont.bold(28))
                        .foregroundStyle(KodaColors.onSurface)

                    Text("Start your first meeting or record a personal note.")
                        .font(KodaFont.regular(16))
                        .foregroundStyle(Color(hex: "#E3BEB6").opacity(0.75))
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: 280)
                }

                Spacer()

                VStack(spacing: 18) {
                    Button {
                        Haptics.success()
                        router.replace(with: .main)
                    } label: {
                        HStack(spacing: 8) {
                            Text("Go to meetings")
                                .font(KodaFont.bold(16))
                            Image(systemName: "arrow.right")
                                .font(.system(size: 16, weight: .bold))
                        }
                        .foregroundStyle(KodaColors.orangeDark)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(KodaColors.brandOrange)
                        .clipShape(RoundedRectangle(cornerRadius: KodaRadii.button))
                        .shadow(color: KodaColors.brandOrange.opacity(0.45), radius: 20)
                    }
                    .buttonStyle(KodaPressStyle(pressedScale: 0.97))

                    OnboardingProgressDots(activeIndex: 3)
                }
                .padding(.bottom, 34)
            }
            .padding(.horizontal, KodaSpacing.pageMargin)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }
}
