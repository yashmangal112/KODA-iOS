import SwiftUI

/// Root view switching smoothly across Splash, Onboarding, Auth, and Main tabs,
/// overlaid with the global ToastBanner.
struct RootView: View {
    @Environment(AppRouter.self) private var router
    @Environment(ToastManager.self) private var toast

    var body: some View {
        ZStack(alignment: .top) {
            Group {
                switch router.currentRoute {
                case .splash:
                    SplashView()
                case .onboarding5a:
                    OnboardingIntroView()
                case .onboarding5b:
                    OnboardingDeviceView()
                case .onboarding5c:
                    OnboardingToolsView()
                case .onboarding5d:
                    OnboardingReadyView()
                case .login:
                    LoginView()
                case .register:
                    RegisterView()
                case .verifyToken(let email):
                    VerifyTokenView(email: email)
                case .main:
                    MainTabView()
                }
            }
            .transition(.opacity)

            if let currentToast = toast.currentToast {
                ToastBannerView(toast: currentToast) {
                    toast.dismiss()
                }
                .padding(.top, 8)
                .zIndex(999)
            }
        }
        .preferredColorScheme(.dark)
        .task {
            await APIClient.shared.setErrorHandlers(
                networkError: {
                    Task { @MainActor in
                        toast.showNetworkError()
                    }
                },
                unauthorized: {
                    Task { @MainActor in
                        toast.showError("Session expired. Please sign in again.")
                        router.replace(with: .login)
                    }
                }
            )
        }
    }
}
