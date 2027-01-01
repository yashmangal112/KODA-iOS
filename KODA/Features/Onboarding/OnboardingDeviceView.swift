import SwiftUI

/// Onboarding 5B — "Place KODA in the room".
/// Mirrors `app/(auth)/onboarding-5b.tsx`.
struct OnboardingDeviceView: View {
    @Environment(AppRouter.self) private var router
    @State private var appeared = false

    var body: some View {
        ZStack {
            KodaColors.background.ignoresSafeArea()

            VStack(spacing: 0) {
                // Skip bar
                HStack {
                    Spacer()
                    Button {
                        router.replace(with: .onboarding5c)
                    } label: {
                        Text("Skip")
                            .font(KodaFont.medium(13))
                            .foregroundStyle(KodaColors.muted)
                            .padding(.vertical, 8)
                            .padding(.horizontal, 4)
                    }
                }
                .frame(height: 52)

                Spacer()

                // Main content
                VStack(spacing: 28) {
                    ZStack {
                        Circle()
                            .fill(KodaColors.brandOrange.opacity(0.14))
                            .frame(width: 180, height: 180)
                            .blur(radius: 40)

                        Image("device-connect")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 132, height: 132)
                            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 24, style: .continuous)
                                    .stroke(KodaColors.border, lineWidth: 1)
                            )
                            .shadow(color: KodaColors.brandOrange.opacity(0.18), radius: 22)
                    }

                    VStack(spacing: 12) {
                        Text("Place KODA in the room")
                            .font(KodaFont.bold(30))
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.center)

                        Text("The device captures every voice. You only need the app to review and act.")
                            .font(KodaFont.regular(15))
                            .foregroundStyle(KodaColors.muted)
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)
                            .frame(maxWidth: 290)
                    }
                }
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 18)

                Spacer()

                // Footer
                VStack(spacing: KodaSpacing.md) {
                    Button {
                        Haptics.medium()
                        router.replace(with: .onboarding5c)
                    } label: {
                        HStack(spacing: 8) {
                            Text("I have my device")
                                .font(KodaFont.semiBold(17))
                            Image(systemName: "arrow.right")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .foregroundStyle(KodaColors.buttonTextDark)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(KodaColors.brandOrange)
                        .clipShape(RoundedRectangle(cornerRadius: KodaRadii.button))
                        .shadow(color: KodaColors.brandOrange.opacity(0.32), radius: 16)
                    }
                    .buttonStyle(KodaPressStyle(pressedScale: 0.97))

                    Button {
                        router.replace(with: .onboarding5c)
                    } label: {
                        Text("I don't have one yet")
                            .font(KodaFont.medium(13))
                            .foregroundStyle(KodaColors.muted)
                    }

                    OnboardingProgressDots(activeIndex: 1)
                        .padding(.top, 4)
                }
                .padding(.bottom, 28)
            }
            .padding(.horizontal, KodaSpacing.pageMargin)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                appeared = true
            }
        }
    }
}

/// Shared 4-dot progress indicator for Onboarding 5B–5D.
struct OnboardingProgressDots: View {
    let activeIndex: Int

    var body: some View {
        HStack(spacing: 10) {
            ForEach(0..<4, id: \.self) { index in
                Circle()
                    .fill(index == activeIndex ? KodaColors.brandOrange : KodaColors.surfaceHighest)
                    .frame(width: 8, height: 8)
                    .shadow(
                        color: index == activeIndex ? KodaColors.brandOrange.opacity(0.65) : .clear,
                        radius: 6
                    )
            }
        }
    }
}
