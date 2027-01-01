import Foundation

/// Typed API error model — mirrors `lib/apiErrors.js` from KODA-master-Android.
enum APIError: LocalizedError, Equatable {
    case invalidURL
    case network
    case unauthorized
    case decoding(String)
    case server(statusCode: Int, message: String, fieldErrors: [String: String])
    case unknown(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid server URL."
        case .network:
            return "Check your connection and try again."
        case .unauthorized:
            return "Session expired. Please sign in again."
        case .decoding(let details):
            return "Could not parse server response (\(details))."
        case .server(_, let message, _):
            return message
        case .unknown(let message):
            return message
        }
    }

    var fieldErrors: [String: String] {
        if case .server(_, _, let errors) = self {
            return errors
        }
        return [:]
    }

    var isNetworkError: Bool {
        if case .network = self { return true }
        return false
    }

    /// Parses FastAPI / generic JSON error envelopes into a readable message + field errors.
    static func from(statusCode: Int, data: Data) -> APIError {
        if statusCode == 401 {
            return .unauthorized
        }

        let fallback = "Something went wrong. Please try again."

        guard !data.isEmpty else {
            return .server(statusCode: statusCode, message: fallback, fieldErrors: [:])
        }

        if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            var message = fallback
            if let msg = json["message"] as? String, !msg.isEmpty {
                message = msg
            } else if let errStr = json["error"] as? String, !errStr.isEmpty {
                message = errStr
            } else if let errDict = json["error"] as? [String: Any],
                      let errMsg = errDict["message"] as? String, !errMsg.isEmpty {
                message = errMsg
            } else if let detail = json["detail"] as? String, !detail.isEmpty {
                message = detail
            }

            let fields = extractFieldErrors(from: json)
            return .server(statusCode: statusCode, message: message, fieldErrors: fields)
        }

        if let rawText = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines),
           !rawText.isEmpty {
            return .server(statusCode: statusCode, message: rawText, fieldErrors: [:])
        }

        return .server(statusCode: statusCode, message: fallback, fieldErrors: [:])
    }

    private static func extractFieldErrors(from json: [String: Any]) -> [String: String] {
        let rawMap = (json["errors"] as? [String: Any]) ?? (json["field_errors"] as? [String: Any]) ?? [:]
        var result: [String: String] = [:]
        for (key, value) in rawMap {
            if let list = value as? [String], let first = list.first {
                result[key] = first
            } else if let str = value as? String {
                result[key] = str
            }
        }
        return result
    }
}
