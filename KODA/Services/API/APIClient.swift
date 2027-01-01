import Foundation

/// Swift `actor`-based HTTP client mirroring `services/api.js` (Axios instance + interceptors).
///
/// Features:
/// - Automatic `Authorization: Bearer <token>` header injection
/// - Automatic unwrapping of `{ "success": true, "data": ... }` backend envelopes
/// - Centralized 401 unauthorized & network error callbacks
/// - Multipart form-data upload support for personal audio recordings
actor APIClient {
    static let shared = APIClient()

    private let session: URLSession
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder

    private var onNetworkError: (@Sendable () -> Void)?
    private var onUnauthorized: (@Sendable () -> Void)?

    init(session: URLSession? = nil) {
        if let session {
            self.session = session
        } else {
            let config = URLSessionConfiguration.default
            config.timeoutIntervalForRequest = AppConfig.requestTimeout
            config.timeoutIntervalForResource = AppConfig.requestTimeout
            self.session = URLSession(configuration: config)
        }
        self.decoder = JSONDecoder()
        self.encoder = JSONEncoder()
    }

    func setErrorHandlers(
        networkError: @escaping @Sendable () -> Void,
        unauthorized: @escaping @Sendable () -> Void
    ) {
        self.onNetworkError = networkError
        self.onUnauthorized = unauthorized
    }

    // MARK: - JSON Requests

    func request<Response: Decodable>(
        _ endpoint: APIEndpoint,
        body: Encodable? = nil,
        bearerTokenOverride: String? = nil
    ) async throws -> Response {
        let url = try buildURL(for: endpoint)
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = endpoint.method.rawValue
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("application/json", forHTTPHeaderField: "Accept")

        if let token = bearerTokenOverride ?? SessionStorage.shared.authToken {
            urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        if let body {
            urlRequest.httpBody = try encoder.encode(AnyEncodable(body))
        }

        let data = try await execute(urlRequest, for: endpoint)
        let unwrapped = unwrapEnvelopeIfNeeded(data)

        do {
            return try decoder.decode(Response.self, from: unwrapped)
        } catch {
            throw APIError.decoding(error.localizedDescription)
        }
    }

    func requestVoid(
        _ endpoint: APIEndpoint,
        body: Encodable? = nil
    ) async throws {
        let url = try buildURL(for: endpoint)
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = endpoint.method.rawValue
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if let token = SessionStorage.shared.authToken {
            urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        if let body {
            urlRequest.httpBody = try encoder.encode(AnyEncodable(body))
        }

        _ = try await execute(urlRequest, for: endpoint)
    }

    // MARK: - Multipart Upload

    func uploadMultipart<Response: Decodable>(
        _ endpoint: APIEndpoint,
        fileData: Data,
        fileName: String,
        mimeType: String,
        fieldName: String = "audio",
        extraFields: [String: String] = [:]
    ) async throws -> Response {
        let url = try buildURL(for: endpoint)
        let boundary = "Boundary-\(UUID().uuidString)"

        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = endpoint.method.rawValue
        urlRequest.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        if let token = SessionStorage.shared.authToken {
            urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        var body = Data()
        for (key, value) in extraFields {
            body.append("--\(boundary)\r\n")
            body.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n")
            body.append("\(value)\r\n")
        }

        body.append("--\(boundary)\r\n")
        body.append("Content-Disposition: form-data; name=\"\(fieldName)\"; filename=\"\(fileName)\"\r\n")
        body.append("Content-Type: \(mimeType)\r\n\r\n")
        body.append(fileData)
        body.append("\r\n--\(boundary)--\r\n")

        urlRequest.httpBody = body

        let data = try await execute(urlRequest, for: endpoint)
        let unwrapped = unwrapEnvelopeIfNeeded(data)
        return try decoder.decode(Response.self, from: unwrapped)
    }

    // MARK: - Helpers

    private func buildURL(for endpoint: APIEndpoint) throws -> URL {
        guard var components = URLComponents(
            url: AppConfig.apiBaseURL.appendingPathComponent(endpoint.path),
            resolvingAgainstBaseURL: false
        ) else {
            throw APIError.invalidURL
        }
        components.queryItems = endpoint.queryItems
        guard let url = components.url else {
            throw APIError.invalidURL
        }
        return url
    }

    private func execute(_ request: URLRequest, for endpoint: APIEndpoint) async throws -> Data {
        do {
            let (data, response) = try await session.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.unknown("Invalid server response.")
            }

            guard (200...299).contains(httpResponse.statusCode) else {
                if httpResponse.statusCode == 401 && !endpoint.isPublicAuth {
                    if SessionStorage.shared.authToken != nil {
                        SessionStorage.shared.clearAuthToken()
                        onUnauthorized?()
                    }
                }
                throw APIError.from(statusCode: httpResponse.statusCode, data: data)
            }

            return data
        } catch let error as APIError {
            throw error
        } catch is URLError {
            onNetworkError?()
            throw APIError.network
        } catch {
            throw APIError.unknown(error.localizedDescription)
        }
    }

    /// Mirrors Android response interceptor:
    /// `if (response.data?.success && response.data?.data !== undefined) response.data = response.data.data;`
    private func unwrapEnvelopeIfNeeded(_ data: Data) -> Data {
        guard let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let success = obj["success"] as? Bool, success,
              let inner = obj["data"],
              let innerData = try? JSONSerialization.data(withJSONObject: inner) else {
            return data
        }
        return innerData
    }
}

private struct AnyEncodable: Encodable {
    private let encodeBlock: (Encoder) throws -> Void

    init(_ value: Encodable) {
        self.encodeBlock = { encoder in
            try value.encode(to: encoder)
        }
    }

    func encode(to encoder: Encoder) throws {
        try encodeBlock(encoder)
    }
}

private extension Data {
    mutating func append(_ string: String) {
        if let data = string.data(using: .utf8) {
            append(data)
        }
    }
}
