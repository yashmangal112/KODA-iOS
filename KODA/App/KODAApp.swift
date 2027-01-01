import SwiftUI

@main
@MainActor
struct KODAApp: App {
    @State private var router = AppRouter()
    @State private var authStore = AuthStore()
    @State private var invalidationStore = MeetingInvalidationStore()
    @State private var toastManager = ToastManager()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(router)
                .environment(authStore)
                .environment(invalidationStore)
                .environment(toastManager)
                .onOpenURL { url in
                    handleIncomingURL(url)
                }
        }
    }

    /// Deep-link entry point for Phase 2 Supabase OAuth callbacks (`koda://auth/callback`).
    private func handleIncomingURL(_ url: URL) {
        guard url.scheme == AppConfig.oauthRedirectScheme else { return }
        // Phase 2: Exchange OAuth code for session via Supabase Swift SDK,
        // call AuthService().sendOAuthSessionToBackend(supabaseToken:),
        // then router.replace(with: .main).
    }
}
