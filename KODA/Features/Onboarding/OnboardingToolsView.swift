import SwiftUI

/// Onboarding 5C — "Connect your tools" with animated KODA integration hub.
/// Mirrors `app/(auth)/onboarding-5c.tsx`.
struct OnboardingToolsView: View {
    @Environment(AppRouter.self) private var router

    @State private var appeared = false
    @State private var hubRotation: Double = 45
    @State private var pulseProgress: CGFloat = -24

    var body: some View {
        ZStack {
            KodaColors.background.ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Button {
                        router.replace(with: .onboarding5d)
                    } label: {
                        Text("Skip")
                            .font(KodaFont.medium(12))
                            .foregroundStyle(KodaColors.muted)
                    }
                }
                .frame(height: 52)

                Spacer()

                VStack(spacing: 38) {
                    // Integration diagram
                    ZStack {
                        RoundedRectangle(cornerRadius: 80)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        KodaColors.brandOrange.opacity(0.16),
                                        KodaColors.brandOrange.opacity(0.04),
                                        .clear
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(width: 320, height: 180)

                        Rectangle()
                            .fill(KodaColors.inactiveDot.opacity(0.12))
                            .frame(height: 1)

                        HStack(spacing: 14) {
                            VStack(spacing: 12) {
                                appTile(icon: "checklist")
                                appTile(icon: "square.3.layers.3d")
                            }

                            connectingLine

                            // Rotating KODA diamond hub
                            ZStack {
                                RoundedRectangle(cornerRadius: 24)
                                    .stroke(KodaColors.brandOrange.opacity(0.22), lineWidth: 1.5)
                                    .frame(width: 96, height: 96)

                                Circle()
                                    .fill(KodaColors.brandOrange.opacity(0.10))
                                    .frame(width: 120, height: 120)

                                RoundedRectangle(cornerRadius: 20)
                                    .fill(KodaColors.brandOrange)
                                    .frame(width: 80, height: 80)
                                    .rotationEffect(.degrees(hubRotation))
                                    .shadow(color: KodaColors.brandOrange.opacity(0.38), radius: 18)

                                Text("K")
                                    .font(KodaFont.bold(26))
                                    .foregroundStyle(KodaColors.buttonTextDark)
                            }
                            .frame(width: 96, height: 96)

                            connectingLine

                            VStack(spacing: 12) {
                                appTile(icon: "note.text")
                                appTile(icon: "calendar")
                            }
                        }
                    }

                    VStack(spacing: 12) {
                        Text("Connect your tools")
                            .font(KodaFont.bold(28))
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.center)

                        Text("KODA pushes action items and summaries to where your team already works.")
                            .font(KodaFont.regular(14))
                            .foregroundStyle(KodaColors.muted)
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)
                            .frame(maxWidth: 280)
                    }
                }
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 16)

                Spacer()

                // Footer
                VStack(spacing: KodaSpacing.md) {
                    Button {
                        Haptics.medium()
                        router.replace(with: .onboarding5d)
                    } label: {
                        HStack(spacing: 8) {
                            Text("Connect apps")
                                .font(KodaFont.semiBold(17))
                            Image(systemName: "arrow.right")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .foregroundStyle(KodaColors.buttonTextDark)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(KodaColors.brandOrange)
                        .clipShape(RoundedRectangle(cornerRadius: KodaRadii.button))
                        .shadow(color: KodaColors.brandOrange.opacity(0.32), radius: 18)
                    }
                    .buttonStyle(KodaPressStyle(pressedScale: 0.97))

                    Button {
                        router.replace(with: .onboarding5d)
                    } label: {
                        Text("I'll do this later")
                            .font(KodaFont.medium(13))
                            .foregroundStyle(KodaColors.muted)
                    }

                    OnboardingProgressDots(activeIndex: 2)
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
            withAnimation(.linear(duration: 24).repeatForever(autoreverses: false)) {
                hubRotation = 405
            }
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: false)) {
                pulseProgress = 24
            }
        }
    }

    private func appTile(icon: String) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: KodaRadii.card)
                .fill(KodaColors.surfaceContainer)
                .overlay(
                    RoundedRectangle(cornerRadius: KodaRadii.card)
                        .stroke(KodaColors.border, lineWidth: 1)
                )
                .frame(width: 52, height: 52)

            Image(systemName: icon)
                .font(.system(size: 20, weight: .medium))
                .foregroundStyle(.white)
        }
    }

    private var connectingLine: some View {
        ZStack {
            Rectangle()
                .fill(KodaColors.inactiveDot.opacity(0.3))
                .frame(width: 48, height: 1)

            Circle()
                .fill(KodaColors.brandOrange)
                .frame(width: 7, height: 7)
                .shadow(color: KodaColors.brandOrange, radius: 5)
                .offset(x: pulseProgress)
        }
        .frame(width: 48, height: 12)
    }
}
