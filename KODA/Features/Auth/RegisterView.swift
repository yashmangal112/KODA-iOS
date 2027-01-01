import SwiftUI

@MainActor
/// Register / "Initialize Account" screen — mirrors `app/(auth)/register.tsx`.
struct RegisterView: View {
    @Environment(AppRouter.self) private var router
    @Environment(AuthStore.self) private var authStore
    @Environment(ToastManager.self) private var toast

    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var showPassword = false
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var fieldErrors: [String: String] = [:]

    @FocusState private var focusedField: Field?
    private enum Field { case name, email, password }

    private let authService = AuthService()

    var body: some View {
        VStack(spacing: 0) {
                // Header bar
                HStack {
                    Spacer()
                    KodaWordmark(kodColor: KodaColors.onSurface)
                    Spacer()
                }
                .frame(height: 60)
                .overlay(alignment: .bottom) {
                    Rectangle().fill(Color.white.opacity(0.04)).frame(height: 1)
                }

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        VStack(spacing: 6) {
                            Text("Initialize Account")
                                .font(KodaFont.bold(28))
                                .foregroundStyle(.white)
                            Text("Set up your workspace for precision recording.")
                                .font(KodaFont.regular(14))
                                .foregroundStyle(KodaColors.muted)
                        }
                        .padding(.top, 28)
                        .padding(.bottom, 34)

                        VStack(spacing: KodaSpacing.md) {
                            KodaTextField(
                                label: "Full Name",
                                uppercaseLabel: true,
                                placeholder: "Enter your name",
                                text: $name,
                                autocapitalization: .words,
                                isFocused: focusedField == .name,
                                fieldError: fieldErrors["name"],
                                focusBorderColor: KodaColors.brandOrange
                            )
                            .focused($focusedField, equals: .name)
                            .disabled(isLoading)

                            KodaTextField(
                                label: "Work Email",
                                uppercaseLabel: true,
                                placeholder: "name@company.com",
                                text: $email,
                                keyboardType: .emailAddress,
                                isFocused: focusedField == .email,
                                fieldError: fieldErrors["email"],
                                focusBorderColor: KodaColors.brandOrange
                            )
                            .focused($focusedField, equals: .email)
                            .disabled(isLoading)

                            KodaTextField(
                                label: "Security Key",
                                uppercaseLabel: true,
                                placeholder: "Min. 8 characters",
                                text: $password,
                                isSecure: !showPassword,
                                isFocused: focusedField == .password,
                                fieldError: fieldErrors["password"],
                                focusBorderColor: KodaColors.brandOrange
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

                            if let errorMessage {
                                Text(errorMessage)
                                    .font(KodaFont.regular(13))
                                    .foregroundStyle(KodaColors.danger)
                                    .multilineTextAlignment(.center)
                            }

                            Button {
                                Task { await handleCreateAccount() }
                            } label: {
                                Group {
                                    if isLoading {
                                        KodaDotsLoader(
                                            activeColor: Color.white,
                                            inactiveColor: Color.white.opacity(0.35)
                                        )
                                    } else {
                                        Text("Create Account")
                                            .font(KodaFont.semiBold(17))
                                            .foregroundStyle(.white)
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(KodaColors.orangeGradient)
                                .clipShape(RoundedRectangle(cornerRadius: KodaRadii.button))
                                .shadow(color: KodaColors.brandOrange.opacity(0.32), radius: 18)
                            }
                            .buttonStyle(KodaPressStyle(pressedScale: 0.97))
                            .disabled(isLoading)
                            .padding(.top, 4)
                        }

                        OrDividerView(label: "OR CONTINUE WITH")
                            .padding(.vertical, 26)

                        VStack(spacing: KodaSpacing.sm) {
                            SocialAuthButton(
                                label: "Sign up with Google",
                                disabled: isLoading,
                                logo: .google
                            ) {
                                Task { await handleMockSocialSignUp(provider: "Google") }
                            }

                            SocialAuthButton(
                                label: "Sign up with Outlook",
                                disabled: isLoading,
                                logo: .microsoft
                            ) {
                                Task { await handleMockSocialSignUp(provider: "Outlook") }
                            }
                        }

                        HStack(spacing: 4) {
                            Text("Already have an account?")
                                .font(KodaFont.regular(14))
                                .foregroundStyle(Color(hex: "#E3BEB6").opacity(0.55))
                            Button {
                                router.replace(with: .login)
                            } label: {
                                Text("Login")
                                    .font(KodaFont.bold(14))
                                    .foregroundStyle(KodaColors.brandOrange)
                            }
                        }
                        .padding(.top, 28)
                        .padding(.bottom, 28)
                    }
                    .padding(.horizontal, KodaSpacing.pageMargin)
                .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.always)
            .scrollDismissesKeyboard(.interactively)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            ZStack {
                KodaColors.background
                Circle()
                    .fill(KodaColors.brandOrange.opacity(0.06))
                    .frame(width: 360, height: 360)
                    .offset(y: 340)
                    .blur(radius: 40)
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)
        }
    }

    private func handleCreateAccount() async {
        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        let trimmedEmail = email.trimmingCharacters(in: .whitespaces)

        fieldErrors = [:]
        if trimmedName.isEmpty {
            errorMessage = "Please enter your name."
            return
        }
        if trimmedEmail.isEmpty || !trimmedEmail.contains("@") {
            errorMessage = "Enter a valid email."
            return
        }
        if password.count < 8 {
            errorMessage = "Password must be at least 8 characters."
            return
        }

        errorMessage = nil
        isLoading = true

        do {
            let response = try await authService.register(
                name: trimmedName,
                email: trimmedEmail,
                password: password
            )
            let msg = (response.alreadyRegistered ?? false)
                ? "OTP resent to your email"
                : "Account created. Check your email for a code."
            toast.showSuccess(msg)
            router.replace(with: .verifyToken(email: trimmedEmail))
        } catch let apiError as APIError {
            if !apiError.fieldErrors.isEmpty {
                fieldErrors = apiError.fieldErrors
            } else {
                errorMessage = apiError.localizedDescription
                toast.showError(apiError.localizedDescription)
            }
        } catch {
            errorMessage = error.localizedDescription
            toast.showError(error.localizedDescription)
        }

        isLoading = false
    }

    private func handleMockSocialSignUp(provider: String) async {
        isLoading = true
        do {
            _ = try await authService.sendOAuthSessionToBackend(supabaseToken: "mock-supabase-token")
            authStore.refreshAuthState()
            toast.showSuccess("Signed up with \(provider) (Mock)")
            router.replace(with: .onboarding5b)
        } catch {
            toast.showError(error.localizedDescription)
        }
        isLoading = false
    }
}
