import SwiftUI
import Observation

/// All top-level routes in KODA iOS — mirrors Expo Router's folder structure.
enum AppRoute: Equatable {
    case splash
    case onboarding5a
    case onboarding5b
    case onboarding5c
    case onboarding5d
    case login
    case register
    case verifyToken(email: String)
    case main
}

/// Manages top-level screen transitions with smooth animations.
/// Also mirrors `lib/navigation.js` route resolution logic.
@Observable
@MainActor
final class AppRouter {
    var currentRoute: AppRoute = .splash

    private let storage = SessionStorage.shared
    private let authService = AuthService()

    func replace(with route: AppRoute) {
        withAnimation(.easeInOut(duration: 0.35)) {
            currentRoute = route
        }
    }

    func resolvePostSplashRoute() async -> AppRoute {
        let onboardingDone = storage.isOnboarding5aDone
        let token = storage.authToken
        let pendingVerify = storage.isPendingVerification

        if !onboardingDone {
            return .onboarding5a
        }

        guard token != nil else {
            return .login
        }

        let validation = await authService.validateAuthToken()
        if !validation.valid {
            if validation.reason == .network {
                return .main
            }
            return .login
        }

        if pendingVerify {
            return .verifyToken(email: storage.userEmail ?? "")
        }

        return .main
    }

    func resolvePostLoginRoute(email: String) -> AppRoute {
        if !storage.isOnboarding5aDone {
            return .onboarding5a
        }
        if storage.isPendingVerification {
            return .verifyToken(email: email)
        }
        return .main
    }

    func resolvePostVerifyRoute() -> AppRoute {
        .onboarding5b
    }
}
