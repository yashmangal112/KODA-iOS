import Foundation

/// OAuth helper service — mirrors `services/socialAuth.ts`.
///
/// Phase 1: Returns a placeholder URL / simulates OAuth success without network calls.
/// Phase 2: Wire `ASWebAuthenticationSession` with the Supabase Swift SDK using
/// `AppConfig.oauthRedirectScheme` (`koda://auth/callback`).
enum SocialAuthProvider: String {
    case google
    case microsoft = "azure"
}

struct SocialAuthService {
    func buildOAuthURL(for provider: SocialAuthProvider) async throws -> URL {
        guard var components = URLComponents(string: "\(AppConfig.Supabase.urlString)/auth/v1/authorize") else {
            throw APIError.invalidURL
        }

        var queryItems = [
            URLQueryItem(name: "provider", value: provider.rawValue),
            URLQueryItem(name: "redirect_to", value: AppConfig.oauthRedirectURL.absoluteString)
        ]

        if provider == .google {
            queryItems.append(URLQueryItem(name: "access_type", value: "offline"))
            queryItems.append(URLQueryItem(name: "prompt", value: "consent"))
        } else {
            queryItems.append(URLQueryItem(name: "scopes", value: "email profile openid"))
        }

        components.queryItems = queryItems

        guard let url = components.url else {
            throw APIError.invalidURL
        }
        return url
    }
}
