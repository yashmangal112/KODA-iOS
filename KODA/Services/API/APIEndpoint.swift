import Foundation

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case patch = "PATCH"
    case delete = "DELETE"
}

/// Centralized catalog of every KODA backend endpoint (mirrors Android `services/*.js`).
enum APIEndpoint {
    // Auth
    case register
    case login
    case verifyOTP
    case resendOTP
    case oauthLogin
    case me

    // Meetings
    case meetings(page: Int, limit: Int, type: MeetingType?)
    case meeting(id: String)
    case meetingTranscript(id: String)
    case askMeeting(id: String)
    case patchMeeting(id: String)
    case archiveMeeting(id: String)

    // Devices
    case listDevices
    case activePairedDevice
    case nearbyDevices
    case pairDevice
    case resetDevice(id: String)

    // Integrations
    case integrations
    case connectIntegration(service: String)

    // Recordings
    case uploadPersonalRecording

    var path: String {
        switch self {
        case .register: "/api/v1/auth/register"
        case .login: "/api/v1/auth/login"
        case .verifyOTP: "/api/v1/auth/verify-otp"
        case .resendOTP: "/api/v1/auth/resend-otp"
        case .oauthLogin: "/api/v1/auth/oauth-login"
        case .me: "/api/v1/auth/me"

        case .meetings: "/api/v1/meetings"
        case .meeting(let id): "/api/v1/meetings/\(id)"
        case .meetingTranscript(let id): "/api/v1/meetings/\(id)/transcript"
        case .askMeeting(let id): "/api/v1/meetings/\(id)/ask"
        case .patchMeeting(let id): "/api/v1/meetings/\(id)"
        case .archiveMeeting(let id): "/api/v1/meetings/\(id)"

        case .listDevices: "/api/v1/devices"
        case .activePairedDevice: "/api/v1/devices/active_paired"
        case .nearbyDevices: "/api/v1/devices/nearby"
        case .pairDevice: "/api/v1/devices/pair"
        case .resetDevice(let id): "/api/v1/devices/\(id)/reset"

        case .integrations: "/api/v1/integrations"
        case .connectIntegration(let service): "/api/v1/integrations/\(service)/connect"

        case .uploadPersonalRecording: "/api/v1/recordings/personal"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .me, .meetings, .meeting, .meetingTranscript, .listDevices, .activePairedDevice, .nearbyDevices, .integrations:
            return .get
        case .register, .login, .verifyOTP, .resendOTP, .oauthLogin, .askMeeting, .pairDevice, .resetDevice, .connectIntegration, .uploadPersonalRecording:
            return .post
        case .patchMeeting:
            return .patch
        case .archiveMeeting:
            return .delete
        }
    }

    var queryItems: [URLQueryItem]? {
        switch self {
        case .meetings(let page, let limit, let type):
            var items = [
                URLQueryItem(name: "page", value: String(page)),
                URLQueryItem(name: "limit", value: String(limit))
            ]
            if let type {
                items.append(URLQueryItem(name: "type", value: type.rawValue))
            }
            return items
        default:
            return nil
        }
    }

    /// Public auth routes should NOT trigger a global 401 session-expired redirect.
    var isPublicAuth: Bool {
        switch self {
        case .login, .register, .verifyOTP, .resendOTP:
            return true
        default:
            return false
        }
    }
}
