import Foundation
import Observation

/// Global authentication & session store — mirrors `contexts/AuthContext.tsx`.
@Observable
@MainActor
final class AuthStore {
    var isLoading = true
    var isAuthenticated = false
    var onboarding5aDone = false
    var pendingVerification = false
    var currentUser: UserProfile = MockData.currentUser

    private let storage = SessionStorage.shared

    init() {
        refreshAuthState()
    }

    func refreshAuthState() {
        let token = storage.authToken
        onboarding5aDone = storage.isOnboarding5aDone
        pendingVerification = storage.isPendingVerification
        isAuthenticated = token != nil && !(token?.isEmpty ?? true)
        isLoading = false
    }

    func markOnboarding5aDone() {
        storage.isOnboarding5aDone = true
        onboarding5aDone = true
    }

    func signOut() {
        storage.clearSession()
        refreshAuthState()
    }
}
