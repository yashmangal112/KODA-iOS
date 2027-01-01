import Foundation

struct UserProfile: Codable, Identifiable, Equatable {
    let id: String
    var name: String
    var email: String
    var avatarUrl: String?

    var initial: String {
        name.trimmingCharacters(in: .whitespaces).first.map { String($0).uppercased() } ?? "K"
    }

    var firstName: String {
        name.split(separator: " ").first.map(String.init) ?? name
    }

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case email
        case avatarUrl = "avatar_url"
    }
}

struct AuthResponse: Codable {
    let token: String?
    let accessToken: String?
    let user: UserProfile?
    let requiresVerification: Bool?
    let pendingVerification: Bool?
    let emailVerified: Bool?
    let alreadyRegistered: Bool?

    var resolvedToken: String? {
        token ?? accessToken
    }

    var needsVerification: Bool {
        (requiresVerification ?? false) ||
        (pendingVerification ?? false) ||
        (emailVerified == false)
    }

    enum CodingKeys: String, CodingKey {
        case token
        case accessToken = "access_token"
        case user
        case requiresVerification = "requires_verification"
        case pendingVerification = "pending_verification"
        case emailVerified = "email_verified"
        case alreadyRegistered = "already_registered"
    }
}

struct TokenValidationResult: Equatable {
    enum Reason: String {
        case valid
        case noToken = "no_token"
        case expired
        case network
        case unknown
    }

    let valid: Bool
    let reason: Reason
}
