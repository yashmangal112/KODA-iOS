import Foundation

/// Central runtime configuration for KODA iOS.
///
/// Phase 1: `useMockData` is `true` so the entire app runs smoothly with realistic
/// local data and simulated network latency.
/// Phase 2: Switch `useMockData` to `false` (and configure `apiBaseURL` / Supabase keys
/// via xcconfig or environment) to talk directly to the live FastAPI backend.
enum AppConfig {
    /// Toggle between Phase 1 dummy data mode and Phase 2 live API mode.
    static let useMockData: Bool = true

    /// Simulated latency (in nanoseconds) used during Phase 1 mock requests so
    /// loaders and animations feel realistic.
    static let mockLatencyNanoseconds: UInt64 = 450_000_000

    /// Base URL for the KODA FastAPI backend (mirrors `EXPO_PUBLIC_API_URL`).
    static let apiBaseURL: URL = {
        if let raw = Bundle.main.object(forInfoDictionaryKey: "KODA_API_URL") as? String,
           let url = URL(string: raw),
           !raw.isEmpty {
            return url
        }
        return URL(string: "https://koda-heart.onrender.com")!
    }()

    /// Default HTTP request timeout (matches Axios `timeout: 30000`).
    static let requestTimeout: TimeInterval = 30

    /// Deep-link callback URL scheme for OAuth (matches `koda://auth/callback`).
    static let oauthRedirectScheme = "koda"
    static let oauthRedirectURL = URL(string: "koda://auth/callback")!

    /// Supabase project config placeholders for Phase 2 OAuth wiring.
    /// Do NOT commit production secrets directly — inject via `.xcconfig` in Phase 2.
    enum Supabase {
        static let urlString = "https://YOUR_PROJECT.supabase.co"
        static let anonKey = "YOUR_SUPABASE_ANON_KEY"
    }
}
