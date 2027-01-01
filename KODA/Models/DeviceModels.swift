import SwiftUI

enum SignalStrength: String, Codable {
    case strong
    case medium
    case weak

    static func from(distanceMeters: Double?) -> SignalStrength {
        guard let distanceMeters else { return .weak }
        if distanceMeters <= 2 { return .strong }
        if distanceMeters <= 5 { return .medium }
        return .weak
    }

    var color: Color {
        switch self {
        case .strong: KodaColors.teal
        case .medium: KodaColors.signalYellow
        case .weak: KodaColors.brandOrange
        }
    }
}

struct KodaDevice: Codable, Identifiable, Equatable {
    let id: String
    var deviceId: String
    var deviceToken: String
    var deviceName: String
    var batteryLevel: Int?
    var lastSeen: String?
    var distance: Double?
    var isCurrentlyPaired: Bool

    var signalStrength: SignalStrength {
        SignalStrength.from(distanceMeters: distance)
    }

    var lastSeenLabel: String {
        guard let date = DateUtils.parseISO(lastSeen) else { return "—" }
        return DateUtils.formatRelativeDay(date)
    }

    var distanceLabel: String {
        guard let distance else { return "Near —" }
        return "Near \(Int(distance.rounded()))m away"
    }

    var batterySystemIcon: String {
        guard let level = batteryLevel else { return "battery.50" }
        switch level {
        case 91...100: return "battery.100"
        case 66...90: return "battery.75"
        case 36...65: return "battery.50"
        case 11...35: return "battery.25"
        default: return "battery.0"
        }
    }

    enum CodingKeys: String, CodingKey {
        case id
        case deviceId = "device_id"
        case deviceToken = "device_token"
        case deviceName = "device_name"
        case deviceLabel = "device_label"
        case batteryLevel = "battery_level"
        case lastSeen = "last_seen"
        case distance
        case isCurrentlyPaired = "is_currently_paired"
    }

    init(
        id: String,
        deviceId: String? = nil,
        deviceToken: String,
        deviceName: String,
        batteryLevel: Int? = nil,
        lastSeen: String? = nil,
        distance: Double? = nil,
        isCurrentlyPaired: Bool = false
    ) {
        self.id = id
        self.deviceId = deviceId ?? id
        self.deviceToken = deviceToken
        self.deviceName = deviceName
        self.batteryLevel = batteryLevel
        self.lastSeen = lastSeen
        self.distance = distance
        self.isCurrentlyPaired = isCurrentlyPaired
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let decodedId = try c.decodeIfPresent(String.self, forKey: .id) ?? UUID().uuidString
        id = decodedId
        deviceId = try c.decodeIfPresent(String.self, forKey: .deviceId) ?? decodedId
        deviceToken = try c.decodeIfPresent(String.self, forKey: .deviceToken) ?? ""
        let name = try c.decodeIfPresent(String.self, forKey: .deviceName)
        let label = try c.decodeIfPresent(String.self, forKey: .deviceLabel)
        deviceName = name ?? label ?? "KODA Device"
        batteryLevel = try c.decodeIfPresent(Int.self, forKey: .batteryLevel)
        lastSeen = try c.decodeIfPresent(String.self, forKey: .lastSeen)
        distance = try c.decodeIfPresent(Double.self, forKey: .distance)
        isCurrentlyPaired = try c.decodeIfPresent(Bool.self, forKey: .isCurrentlyPaired) ?? false
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(deviceId, forKey: .deviceId)
        try c.encode(deviceToken, forKey: .deviceToken)
        try c.encode(deviceName, forKey: .deviceName)
        try c.encodeIfPresent(batteryLevel, forKey: .batteryLevel)
        try c.encodeIfPresent(lastSeen, forKey: .lastSeen)
        try c.encodeIfPresent(distance, forKey: .distance)
        try c.encode(isCurrentlyPaired, forKey: .isCurrentlyPaired)
    }
}

struct DeviceListResponse: Codable {
    let devices: [KodaDevice]
}

struct ActivePairedDeviceResponse: Codable {
    let devices: KodaDevice?
}

struct PairDevicePayload: Codable {
    let deviceToken: String
    let deviceLabel: String

    enum CodingKeys: String, CodingKey {
        case deviceToken = "device_token"
        case deviceLabel = "device_label"
    }
}

struct AppIntegration: Codable, Identifiable, Equatable {
    let id: String
    var label: String
    var systemIcon: String
    var connected: Bool
}
