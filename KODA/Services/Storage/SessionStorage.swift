import Foundation

/// Persistent session & flag storage — mirrors `constants/storage.js` and `services/storage.js`.
/// Auth token lives in the iOS Keychain; non-sensitive UI flags live in `UserDefaults`.
final class SessionStorage {
    static let shared = SessionStorage()

    private enum Keys {
        static let authToken = "auth_token"
        static let onboarding5aDone = "onboarding_5a_done"
        static let pendingVerification = "pending_verification"
        static let userEmail = "user_email"
        static let autoActionItems = "pref_auto_action_items"
        static let autoSpeakerNames = "pref_auto_speaker_names"
    }

    private let defaults = UserDefaults.standard

    private init() {}

    // MARK: - Auth Token (Keychain)

    var authToken: String? {
        get { KeychainService.read(for: Keys.authToken) }
        set {
            if let newValue, !newValue.isEmpty {
                KeychainService.save(newValue, for: Keys.authToken)
            } else {
                KeychainService.delete(for: Keys.authToken)
            }
        }
    }

    func clearAuthToken() {
        KeychainService.delete(for: Keys.authToken)
    }

    // MARK: - Onboarding & Verification Flags

    var isOnboarding5aDone: Bool {
        get { defaults.bool(forKey: Keys.onboarding5aDone) }
        set { defaults.set(newValue, forKey: Keys.onboarding5aDone) }
    }

    var isPendingVerification: Bool {
        get { defaults.bool(forKey: Keys.pendingVerification) }
        set { defaults.set(newValue, forKey: Keys.pendingVerification) }
    }

    var userEmail: String? {
        get { defaults.string(forKey: Keys.userEmail) }
        set {
            if let newValue {
                defaults.set(newValue, forKey: Keys.userEmail)
            } else {
                defaults.removeObject(forKey: Keys.userEmail)
            }
        }
    }

    // MARK: - User Preferences

    var autoActionItems: Bool {
        get { defaults.object(forKey: Keys.autoActionItems) as? Bool ?? true }
        set { defaults.set(newValue, forKey: Keys.autoActionItems) }
    }

    var autoSpeakerNames: Bool {
        get { defaults.object(forKey: Keys.autoSpeakerNames) as? Bool ?? false }
        set { defaults.set(newValue, forKey: Keys.autoSpeakerNames) }
    }

    // MARK: - Clear Session

    func clearSession() {
        clearAuthToken()
        defaults.removeObject(forKey: Keys.pendingVerification)
        defaults.removeObject(forKey: Keys.userEmail)
    }
}
