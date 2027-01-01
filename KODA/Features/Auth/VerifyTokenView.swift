import SwiftUI
import Combine

@MainActor
/// 6-digit OTP email verification screen with native iOS `.oneTimeCode` autofill,
/// shake-on-error feedback, countdown timer, and animated Verified overlay.
/// Mirrors `app/(auth)/verify-token.tsx`.
struct VerifyTokenView: View {
    let email: String

    @Environment(AppRouter.self) private var router
    @Environment(AuthStore.self) private var authStore
    @Environment(ToastManager.self) private var toast

    private let otpLength = 6

    @State private var code = ""
    @State private var isLoading = false
    @State private var hasError = false
    @State private var errorMessage: String?
    @State private var showSuccess = false
    @State private var shakeOffset: CGFloat = 0
    @State private var countdown = 59
    @FocusState private var isInputFocused: Bool

    private let authService = AuthService()
    private let timer = Timer.publish(every: 1.0, on: .main, in: .common).autoconnect()

    private var canResend: Bool { countdown <= 0 }
    private var isComplete: Bool { code.count == otpLength }

    private var formattedCountdown: String {
        String(format: "00:%02d", max(0, countdown))
    }

    var body: some View {
        ZStack {
            KodaColors.background.ignoresSafeArea()

            VStack(spacing: 0) {
                // Top bar
                HStack {
                    Button {
                        router.replace(with: .register)
                    } label: {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundStyle(.white)
                            .frame(width: 40, height: 40, alignment: .leading)
                    }

                    Spacer()

                    Text("Verify Email")
                        .font(KodaFont.semiBold(17))
                        .foregroundStyle(KodaColors.orangeLight)

                    Spacer()

                    Color.clear.frame(width: 40, height: 40)
                }
                .padding(.horizontal, KodaSpacing.pageMargin)
                .frame(height: 60)
                .overlay(alignment: .bottom) {
                    Rectangle().fill(Color.white.opacity(0.04)).frame(height: 1)
                }

                VStack(alignment: .leading, spacing: 0) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Enter Code")
                            .font(KodaFont.bold(28))
                            .foregroundStyle(.white)

                        (
                            Text("We've sent a 6-digit code to ")
                                .foregroundColor(KodaColors.muted)
                            + Text(email.isEmpty ? "your email" : email)
                                .foregroundColor(KodaColors.primaryPeach.opacity(0.9))
                            + Text(". Enter it below to verify your account.")
                                .foregroundColor(KodaColors.muted)
                        )
                        .font(KodaFont.regular(16))
                        .lineSpacing(5)
                    }
                    .padding(.top, 32)
                    .padding(.bottom, 38)

                    // Visual OTP boxes layered over a single native hidden TextField
                    ZStack {
                        TextField("", text: $code)
                            .keyboardType(.numberPad)
                            .textContentType(.oneTimeCode)
                            .focused($isInputFocused)
                            .frame(width: 1, height: 1)
                            .opacity(0.01)
                            .onChange(of: code) { _, newValue in
                                let filtered = String(newValue.filter(\.isNumber).prefix(otpLength))
                                if filtered != newValue {
                                    code = filtered
                                }
                                hasError = false
                                errorMessage = nil
                            }

                        HStack(spacing: 10) {
                            ForEach(0..<otpLength, id: \.self) { index in
                                let char = digit(at: index)
                                let isActive = index == min(code.count, otpLength - 1) && isInputFocused
                                OtpDigitBox(
                                    hasDigit: char != nil,
                                    isFocused: isActive,
                                    hasError: hasError
                                )
                            }
                        }
                        .offset(x: shakeOffset)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            isInputFocused = true
                        }
                    }
                    .frame(maxWidth: .infinity)

                    if let errorMessage {
                        Text(errorMessage)
                            .font(KodaFont.regular(13))
                            .foregroundStyle(KodaColors.danger)
                            .frame(maxWidth: .infinity)
                            .padding(.top, 16)
                    }

                    // Resend row
                    VStack(spacing: 6) {
                        Text("Didn't receive the code?")
                            .font(KodaFont.medium(12))
                            .foregroundStyle(Color(hex: "#E3BEB6").opacity(0.5))

                        Button {
                            Task { await handleResend() }
                        } label: {
                            Text(canResend ? "Resend code" : "Resend code in \(formattedCountdown)")
                                .font(KodaFont.bold(12))
                                .foregroundStyle(canResend ? KodaColors.primaryPeach.opacity(0.9) : Color(hex: "#E3BEB6").opacity(0.32))
                        }
                        .disabled(!canResend)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 22)

                    Spacer()

                    // Verify button
                    Button {
                        Task { await handleVerify() }
                    } label: {
                        Group {
                            if isLoading {
                                KodaDotsLoader(
                                    activeColor: isComplete ? KodaColors.buttonTextDark : KodaColors.orangeLight,
                                    inactiveColor: isComplete ? KodaColors.orangeDark.opacity(0.35) : Color.white.opacity(0.2)
                                )
                            } else {
                                Text("Verify")
                                    .font(KodaFont.semiBold(17))
                                    .foregroundStyle(isComplete ? KodaColors.buttonTextDark : Color(hex: "#E3BEB6").opacity(0.32))
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(isComplete && !isLoading ? KodaColors.brandOrange : KodaColors.surfaceHigh)
                        .clipShape(RoundedRectangle(cornerRadius: KodaRadii.button))
                        .shadow(color: isComplete ? KodaColors.brandOrange.opacity(0.32) : .clear, radius: 16)
                    }
                    .buttonStyle(KodaPressStyle(pressedScale: 0.97))
                    .disabled(!isComplete || isLoading)
                    .padding(.bottom, 28)
                }
                .padding(.horizontal, KodaSpacing.pageMargin)
            }

            if showSuccess {
                VerifiedSuccessOverlay()
                    .transition(.opacity)
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                isInputFocused = true
            }
        }
        .onReceive(timer) { _ in
            if countdown > 0 {
                countdown -= 1
            }
        }
    }

    private func digit(at index: Int) -> Character? {
        guard index < code.count else { return nil }
        return code[code.index(code.startIndex, offsetBy: index)]
    }

    private func handleVerify() async {
        guard isComplete, !isLoading else { return }
        isLoading = true
        hasError = false
        errorMessage = nil

        do {
            _ = try await authService.verifyToken(code: code, email: email)
            authStore.refreshAuthState()
            Haptics.success()

            withAnimation(.easeOut(duration: 0.3)) {
                showSuccess = true
            }
            toast.showSuccess("Email verified")

            try? await Task.sleep(nanoseconds: 1_800_000_000)
            router.replace(with: router.resolvePostVerifyRoute())
        } catch {
            Haptics.error()
            hasError = true
            errorMessage = error.localizedDescription
            code = ""
            triggerShake()
            toast.showError(error.localizedDescription)
        }

        isLoading = false
    }

    private func handleResend() async {
        guard canResend else { return }
        countdown = 59
        code = ""
        hasError = false
        errorMessage = nil
        isInputFocused = true

        do {
            try await authService.resendVerificationCode(email: email)
            toast.showSuccess("Verification code sent")
        } catch {
            toast.showError(error.localizedDescription)
        }
    }

    private func triggerShake() {
        let offsets: [CGFloat] = [10, -10, 8, -8, 0]
        for (i, value) in offsets.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.05) {
                withAnimation(.linear(duration: 0.05)) {
                    shakeOffset = value
                }
            }
        }
    }
}

private struct OtpDigitBox: View {
    let hasDigit: Bool
    let isFocused: Bool
    let hasError: Bool

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: KodaRadii.card)
                .fill(KodaColors.surfaceContainer)
                .overlay(
                    RoundedRectangle(cornerRadius: KodaRadii.card)
                        .fill(KodaColors.brandOrange.opacity(isFocused ? 0.16 : 0))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: KodaRadii.card)
                        .stroke(
                            hasError ? KodaColors.danger : (isFocused ? KodaColors.brandOrange : KodaColors.border),
                            lineWidth: 1.5
                        )
                )

            if hasDigit {
                Text("•")
                    .font(KodaFont.bold(24))
                    .foregroundStyle(hasError ? KodaColors.danger : .white)
                    .transition(.scale(scale: 0.4).combined(with: .opacity))
            }
        }
        .frame(width: 48, height: 56)
        .scaleEffect(hasDigit ? 1.04 : 1.0)
        .animation(.spring(response: 0.22, dampingFraction: 0.65), value: hasDigit)
        .animation(.easeInOut(duration: 0.15), value: isFocused)
    }
}

private struct VerifiedSuccessOverlay: View {
    @State private var circleScale: CGFloat = 0.3

    var body: some View {
        ZStack {
            KodaColors.background.opacity(0.96).ignoresSafeArea()

            VStack(spacing: KodaSpacing.md) {
                ZStack {
                    Circle()
                        .fill(KodaColors.brandOrange)
                        .frame(width: 96, height: 96)
                        .shadow(color: KodaColors.brandOrange.opacity(0.45), radius: 28)

                    Image(systemName: "checkmark")
                        .font(.system(size: 40, weight: .bold))
                        .foregroundStyle(.white)
                }
                .scaleEffect(circleScale)
                .padding(.bottom, 8)

                Text("Verified")
                    .font(KodaFont.bold(32))
                    .foregroundStyle(.white)

                Text("Your identity has been confirmed.")
                    .font(KodaFont.regular(16))
                    .foregroundStyle(KodaColors.muted)
                    .multilineTextAlignment(.center)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.6)) {
                circleScale = 1.0
            }
        }
    }
}
