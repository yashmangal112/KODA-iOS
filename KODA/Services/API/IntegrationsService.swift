import Foundation

/// Third-party integrations API service — mirrors `services/integrations.js`.
struct IntegrationsService {
    private let client: APIClient

    init(client: APIClient = .shared) {
        self.client = client
    }

    struct ConnectResponse: Codable {
        let success: Bool?
        let message: String?
    }

    func getIntegrations() async throws -> [AppIntegration] {
        if AppConfig.useMockData {
            try await Task.sleep(nanoseconds: 250_000_000)
            return MockData.initialIntegrations
        }

        return try await client.request(.integrations)
    }

    func connectIntegration(service: String, credentials: [String: String]) async throws {
        if AppConfig.useMockData {
            try await Task.sleep(nanoseconds: 400_000_000)
            return
        }

        let _: ConnectResponse = try await client.request(
            .connectIntegration(service: service),
            body: credentials
        )
    }
}
