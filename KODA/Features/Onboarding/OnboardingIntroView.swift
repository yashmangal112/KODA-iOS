import SwiftUI
import Combine

private struct OnboardingSlide: Identifiable {
    let id: Int
    let title: String
    let subtitle: String
    let imageName: String
}

/// Onboarding 5A — auto-advancing 3-slide feature showcase carousel.
/// Mirrors `app/(auth)/onboarding-5a.tsx`.
struct OnboardingIntroView: View {
    @Environment(AppRouter.self) private var router
    @Environment(AuthStore.self) private var authStore

    @State private var currentIndex = 0
    @State private var floatUp = false

    private let slides: [OnboardingSlide] = [
        OnboardingSlide(
            id: 0,
            title: "Every word. Every action.",
            subtitle: "Your meetings, finally useful.",
            imageName: "onboarding-1"
        ),
        OnboardingSlide(
            id: 1,
            title: "AI-powered Insights.",
            subtitle: "Summaries generated instantly.",
            imageName: "onboarding-2"
        ),
        OnboardingSlide(
            id: 2,
            title: "Seamless Sync.",
            subtitle: "Push tasks directly to Jira & Slack.",
            imageName: "onboarding-3"
        )
    ]

    private let autoAdvanceTimer = Timer.publish(every: 6.0, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            CinematicBackground()

            VStack(spacing: 0) {
                // Header
                KodaWordmark(kodColor: KodaColors.onSurface)
                    .padding(.top, 24)
                    .padding(.bottom, 12)

                // Swipeable Carousel
                TabView(selection: $currentIndex) {
                    ForEach(slides) { slide in
                        VStack(spacing: 24) {
                            Image(slide.imageName)
                                .resizable()
                                .scaledToFill()
                                .frame(maxWidth: .infinity)
                                .frame(height: 300)
                                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                                        .stroke(Color.white.opacity(0.06), lineWidth: 1)
                                )
                                .shadow(color: .black.opacity(0.45), radius: 24, y: 12)
                                .offset(y: floatUp ? -14 : 0)

                            VStack(spacing: 10) {
                                Text(slide.title)
                                    .font(KodaFont.bold(28))
                                    .foregroundStyle(.white)
                                    .multilineTextAlignment(.center)

                                Text(slide.subtitle)
                                    .font(KodaFont.medium(15))
                                    .foregroundStyle(Color(hex: "#E3BEB6").opacity(0.75))
                                    .multilineTextAlignment(.center)
                                    .frame(maxWidth: 260)
                            }
                        }
                        .padding(.horizontal, KodaSpacing.pageMargin)
                        .tag(slide.id)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                // Footer
                VStack(spacing: 22) {
                    // Animated capsule dots
                    HStack(spacing: 8) {
                        ForEach(slides) { slide in
                            let isActive = currentIndex == slide.id
                            Capsule()
                                .fill(isActive ? KodaColors.brandOrange : Color.white.opacity(0.18))
                                .frame(width: isActive ? 28 : 6, height: 6)
                        }
                    }
                    .animation(.spring(response: 0.35, dampingFraction: 0.78), value: currentIndex)

                    Button {
                        Haptics.medium()
                        authStore.markOnboarding5aDone()
                        router.replace(with: .register)
                    } label: {
                        HStack(spacing: 8) {
                            Text("Get started")
                                .font(KodaFont.bold(17))
                            Image(systemName: "arrow.right")
                                .font(.system(size: 16, weight: .bold))
                        }
                        .foregroundStyle(KodaColors.orangeDark)
                        .frame(maxWidth: .infinity)
                        .frame(height: 58)
                        .background(KodaColors.brandOrange)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .shadow(color: KodaColors.brandOrange.opacity(0.35), radius: 20)
                    }
                    .buttonStyle(KodaPressStyle(pressedScale: 0.97))

                    HStack(spacing: 4) {
                        Text("Already have an account?")
                            .font(KodaFont.regular(13))
                            .foregroundStyle(Color(hex: "#E3BEB6").opacity(0.45))

                        Button {
                            authStore.markOnboarding5aDone()
                            router.replace(with: .login)
                        } label: {
                            Text("Log in")
                                .font(KodaFont.bold(13))
                                .foregroundStyle(KodaColors.brandOrange)
                        }
                    }
                }
                .padding(.horizontal, KodaSpacing.pageMargin)
                .padding(.bottom, 28)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true)) {
                floatUp = true
            }
        }
        .onReceive(autoAdvanceTimer) { _ in
            withAnimation(.easeInOut(duration: 0.5)) {
                currentIndex = (currentIndex + 1) % slides.count
            }
        }
    }
}
