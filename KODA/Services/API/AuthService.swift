import Foundation

/// Authentication API service — mirrors `services/auth.js`.
/// Ready for Phase 2 live wiring by toggling `AppConfig.useMockData = false`.
struct AuthService {
    private let client: APIClient
    private let storage: SessionStorage

    init(client: APIClient = .shared, storage: SessionStorage = .shared) {
        self.client = client
        self.storage = storage
    }

    struct RegisterPayload: Encodable {
        let name: String
        let email: String
        let password: String
    }

    struct LoginPayload: Encodable {
        let email: String
        let password: String
    }

    struct VerifyOTPPayload: Encodable {
        let email: String
        let token: String
    }

    struct ResendOTPPayload: Encodable {
        let email: String
    }

    struct EmptyBody: Encodable {}

    func register(name: String, email: String, password: String) async throws -> AuthResponse {
        if AppConfig.useMockData {
            try await Task.sleep(nanoseconds: AppConfig.mockLatencyNanoseconds)
            storage.userEmail = email
            storage.isPendingVerification = true
            return AuthResponse(
                token: nil,
                accessToken: nil,
                user: UserProfile(id: "mock-user-1", name: name, email: email, avatarUrl: nil),
                requiresVerification: true,
                pendingVerification: true,
                emailVerified: false,
                alreadyRegistered: false
            )
        }

        let response: AuthResponse = try await client.request(
            .register,
            body: RegisterPayload(name: name, email: email, password: password)
        )
        storage.userEmail = email
        if response.requiresVerification == true {
            storage.isPendingVerification = true
        }
        return response
    }

    func login(email: String, password: String) async throws -> AuthResponse {
        if AppConfig.useMockData {
            try await Task.sleep(nanoseconds: AppConfig.mockLatencyNanoseconds)
            let token = "mock-jwt-token-\(UUID().uuidString.prefix(8))"
            storage.authToken = token
            storage.isPendingVerification = false
            storage.userEmail = email
            return AuthResponse(
                token: token,
                accessToken: token,
                user: MockData.currentUser,
                requiresVerification: false,
                pendingVerification: false,
                emailVerified: true,
                alreadyRegistered: nil
            )
        }

        let response: AuthResponse = try await client.request(
            .login,
            body: LoginPayload(email: email, password: password)
        )
        if let token = response.resolvedToken {
            storage.authToken = token
        }
        storage.isPendingVerification = response.needsVerification
        storage.userEmail = email
        return response
    }

    func verifyToken(code: String, email: String) async throws -> AuthResponse {
        if AppConfig.useMockData {
            try await Task.sleep(nanoseconds: AppConfig.mockLatencyNanoseconds)
            guard code.count == 6 else {
                throw APIError.server(statusCode: 400, message: "Invalid code. Please try again.", fieldErrors: [:])
            }
            let token = "mock-verified-jwt-\(UUID().uuidString.prefix(8))"
            storage.authToken = token
            storage.isPendingVerification = false
            return AuthResponse(
                token: token,
                accessToken: token,
                user: MockData.currentUser,
                requiresVerification: false,
                pendingVerification: false,
                emailVerified: true,
                alreadyRegistered: nil
            )
        }

        let response: AuthResponse = try await client.request(
            .verifyOTP,
            body: VerifyOTPPayload(email: email, token: code)
        )
        if let token = response.resolvedToken {
            storage.authToken = token
        }
        storage.isPendingVerification = false
        return response
    }

    func resendVerificationCode(email: String) async throws {
        if AppConfig.useMockData {
            try await Task.sleep(nanoseconds: AppConfig.mockLatencyNanoseconds)
            return
        }
        try await client.requestVoid(.resendOTP, body: ResendOTPPayload(email: email))
    }

    func sendOAuthSessionToBackend(supabaseToken: String) async throws -> AuthResponse {
        if AppConfig.useMockData {
            try await Task.sleep(nanoseconds: AppConfig.mockLatencyNanoseconds)
            let token = "mock-oauth-jwt"
            storage.authToken = token
            return AuthResponse(
                token: token,
                accessToken: token,
                user: MockData.currentUser,
                requiresVerification: false,
                pendingVerification: false,
                emailVerified: true,
                alreadyRegistered: nil
            )
        }

        let response: AuthResponse = try await client.request(
            .oauthLogin,
            body: EmptyBody(),
            bearerTokenOverride: supabaseToken
        )
        if let token = response.resolvedToken {
            storage.authToken = token
        }
        return response
    }

    func validateAuthToken() async -> TokenValidationResult {
        guard let token = storage.authToken, !token.isEmpty else {
            return TokenValidationResult(valid: false, reason: .noToken)
        }

        if AppConfig.useMockData {
            return TokenValidationResult(valid: true, reason: .valid)
        }

        do {
            let _: UserProfile = try await client.request(.me)
            return TokenValidationResult(valid: true, reason: .valid)
        } catch let error as APIError {
            switch error {
            case .unauthorized:
                return TokenValidationResult(valid: false, reason: .expired)
            case .network:
                return TokenValidationResult(valid: false, reason: .network)
            default:
                return TokenValidationResult(valid: false, reason: .unknown)
            }
        } catch {
            return TokenValidationResult(valid: false, reason: .unknown)
        }
    }
}
