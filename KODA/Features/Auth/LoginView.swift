import SwiftUI

/// Login screen — mirrors `app/(auth)/login.tsx`.
@MainActor
struct LoginView: View {
    @Environment(AppRouter.self) private var router
    @Environment(AuthStore.self) private var authStore
    @Environment(ToastManager.self) private var toast

    @State private var email = ""
    @State private var password = ""
    @State private var showPassword = false
    @State private var isLoading = false
    @State private var errorMessage: String?

    @FocusState private var focusedField: Field?
    private enum Field { case email, password }

    private let authService = AuthService()

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 0) {
                    // Wordmark
                    VStack(spacing: 8) {
                        KodaWordmark(kodColor: KodaColors.onSurface, fontSize: 32)
                        Text("YOUR MEETINGS, FINALLY USEFUL.")
                            .font(KodaFont.medium(11))
                            .kerning(2.5)
                            .foregroundStyle(Color(hex: "#E3BEB6").opacity(0.45))
                    }
                    .padding(.top, 44)
                    .padding(.bottom, 44)

                    // Form
                    VStack(spacing: KodaSpacing.md) {
                        KodaTextField(
                            label: "Email Address",
                            placeholder: "name@company.com",
                            text: $email,
                            keyboardType: .emailAddress,
                            isFocused: focusedField == .email
                        )
                        .focused($focusedField, equals: .email)
                        .disabled(isLoading)

                        KodaTextField(
                            label: "Password",
                            placeholder: "••••••••",
                            text: $password,
                            isSecure: !showPassword,
                            isFocused: focusedField == .password
                        ) {
                            Button {
                                showPassword.toggle()
                            } label: {
                                Image(systemName: showPassword ? "eye.slash" : "eye")
                                    .font(.system(size: 16))
                                    .foregroundStyle(KodaColors.onSurfaceVariantSoft)
                            }
                        }
                        .focused($focusedField, equals: .password)
                        .disabled(isLoading)

                        HStack {
                            Spacer()
                            Button {
                                toast.showInfo("Password reset coming in Phase 2")
                            } label: {
                                Text("Forgot Password?")
                                    .font(KodaFont.medium(13))
                                    .foregroundStyle(KodaColors.primaryPeach.opacity(0.8))
                            }
                        }
                        .padding(.top, -4)

                        if let errorMessage {
                            Text(errorMessage)
                                .font(KodaFont.regular(13))
                                .foregroundStyle(KodaColors.danger)
                                .multilineTextAlignment(.center)
                        }

                        // Primary Sign In CTA
                        Button {
                            Task { await handleSignIn() }
                        } label: {
                            Group {
                                if isLoading {
                                    KodaDotsLoader(
                                        activeColor: Color.white,
                                        inactiveColor: Color.white.opacity(0.35)
                                    )
                                } else {
                                    Text("Sign In")
                                        .font(KodaFont.semiBold(17))
                                        .foregroundStyle(.white)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(KodaColors.orangeGradient)
                            .clipShape(RoundedRectangle(cornerRadius: KodaRadii.button))
                            .shadow(color: KodaColors.brandOrange.opacity(0.32), radius: 16)
                        }
                        .buttonStyle(KodaPressStyle(pressedScale: 0.97))
                        .disabled(isLoading)
                        .padding(.top, 4)
                    }

                    OrDividerView(label: "OR")
                        .padding(.vertical, 28)

                    // Social Auth
                    VStack(spacing: KodaSpacing.sm) {
                        SocialAuthButton(
                            label: "Continue with Google",
                            isPill: true,
                            disabled: isLoading,
                            logo: .google
                        ) {
                            Task { await handleMockSocialLogin(provider: "Google") }
                        }

                        SocialAuthButton(
                            label: "Continue with Outlook",
                            isPill: true,
                            disabled: isLoading,
                            logo: .microsoft
                        ) {
                            Task { await handleMockSocialLogin(provider: "Outlook") }
                        }
                    }

                    // Register link
                    HStack(spacing: 4) {
                        Text("Don't have an account?")
                            .font(KodaFont.regular(14))
                            .foregroundStyle(Color(hex: "#E3BEB6").opacity(0.55))
                        Button {
                            router.replace(with: .register)
                        } label: {
                            Text("Register")
                                .font(KodaFont.bold(14))
                                .foregroundStyle(KodaColors.primaryPeach.opacity(0.95))
                        }
                    }
                    .padding(.top, 30)
                    .padding(.bottom, 24)
            }
            .padding(.horizontal, KodaSpacing.pageMargin)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.always)
        .scrollDismissesKeyboard(.interactively)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            ZStack {
                KodaColors.background
                Circle()
                    .fill(KodaColors.brandOrange.opacity(0.08))
                    .frame(width: 420, height: 420)
                    .offset(x: -140, y: -260)
                    .blur(radius: 40)
                Circle()
                    .fill(KodaColors.deviceGreen.opacity(0.06))
                    .frame(width: 340, height: 340)
                    .offset(x: 150, y: 310)
                    .blur(radius: 40)
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)
        }
    }

    private func handleSignIn() async {
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedEmail.isEmpty, !password.isEmpty else {
            errorMessage = "Please fill in all fields."
            return
        }

        errorMessage = nil
        isLoading = true

        do {
            _ = try await authService.login(email: trimmedEmail, password: password)
            authStore.refreshAuthState()
            let nextRoute = router.resolvePostLoginRoute(email: trimmedEmail)
            router.replace(with: nextRoute)
            if nextRoute == .main {
                toast.showSuccess("Signed in successfully")
            }
        } catch {
            errorMessage = error.localizedDescription
            toast.showError(error.localizedDescription)
        }

        isLoading = false
    }

    private func handleMockSocialLogin(provider: String) async {
        isLoading = true
        do {
            _ = try await authService.sendOAuthSessionToBackend(supabaseToken: "mock-supabase-token")
            authStore.refreshAuthState()
            toast.showSuccess("Signed in with \(provider) (Mock)")
            router.replace(with: .main)
        } catch {
            toast.showError(error.localizedDescription)
        }
        isLoading = false
    }
}
