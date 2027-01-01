import SwiftUI

enum MeetingType: String, Codable, CaseIterable {
    case team
    case personal
}

enum MeetingFilter: String, CaseIterable, Identifiable {
    case all
    case team
    case personal

    var id: String { rawValue }

    var label: String {
        switch self {
        case .all: "All"
        case .team: "Team"
        case .personal: "Personal"
        }
    }
}

enum MeetingStatus: String, Codable {
    case recording
    case processing
    case done
    case archived
}

enum IntegrationType: String, Codable, CaseIterable, Identifiable {
    case jira
    case slack
    case notes

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .jira: "Jira"
        case .slack: "Slack"
        case .notes: "Notion"
        }
    }

    var systemIcon: String {
        switch self {
        case .jira: "checklist"
        case .slack: "bubble.left.and.bubble.right.fill"
        case .notes: "doc.text.fill"
        }
    }

    var accentColor: Color {
        switch self {
        case .jira: KodaColors.primaryPeach
        case .slack: KodaColors.teal
        case .notes: KodaColors.onSurface
        }
    }
}

struct ActionItemsCount: Codable, Equatable {
    var count: Int
    var pending: Int
}

struct ActionItem: Codable, Identifiable, Equatable {
    let id: String
    var title: String
    var owner: String
    var dueLabel: String
    var destination: IntegrationType
    var completed: Bool
}

struct Meeting: Codable, Identifiable, Equatable, Hashable {
    let id: String
    var title: String
    var type: MeetingType
    var status: MeetingStatus
    var summary: String
    var startedAt: String
    var endedAt: String?
    var durationSeconds: Int
    var participantsCount: Int
    var integrations: [IntegrationType]
    var pendingActionItems: Int
    var totalActionItems: Int
    var actionsPendingExtraction: Bool
    var edgeColorHex: String?

    var parsedStartDate: Date? { DateUtils.parseISO(startedAt) }
    var parsedEndDate: Date? { DateUtils.parseISO(endedAt) }

    var dateLabel: String {
        DateUtils.buildDateLabel(
            startedAt: parsedStartDate,
            endedAt: parsedEndDate,
            durationSeconds: durationSeconds
        )
    }

    /// Card left-edge accent color:
    /// - `#FF5C3A` ONLY for live (`recording`) meetings
    /// - Cycles across blue, emerald, purple, pink, and gold for non-live meetings
    var edgeColor: Color {
        if status == .recording {
            return KodaColors.edgeLive
        }
        if let edgeColorHex, !edgeColorHex.isEmpty, edgeColorHex.lowercased() != "#ff5c3a" {
            return Color(hex: edgeColorHex)
        }
        let palette = KodaColors.nonLiveEdgePalette
        let index = abs(id.unicodeScalars.reduce(0) { $0 + Int($1.value) }) % palette.count
        return palette[index]
    }

    var isTeam: Bool {
        type == .team || participantsCount > 1
    }

    var actionItemsCount: ActionItemsCount {
        ActionItemsCount(count: totalActionItems, pending: pendingActionItems)
    }

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case type
        case status
        case summary
        case startedAt = "started_at"
        case endedAt = "ended_at"
        case durationSeconds = "duration_seconds"
        case participantsCount = "participants_count"
        case integrations
        case pendingActionItems = "pending_action_items"
        case totalActionItems = "total_action_items"
        case actionsPendingExtraction = "actions_pending_extraction"
        case edgeColorHex = "edge_color"
    }

    init(
        id: String,
        title: String,
        type: MeetingType,
        status: MeetingStatus,
        summary: String,
        startedAt: String,
        endedAt: String? = nil,
        durationSeconds: Int,
        participantsCount: Int,
        integrations: [IntegrationType],
        pendingActionItems: Int = 0,
        totalActionItems: Int = 0,
        actionsPendingExtraction: Bool = false,
        edgeColorHex: String? = nil
    ) {
        self.id = id
        self.title = title
        self.type = type
        self.status = status
        self.summary = summary
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.durationSeconds = durationSeconds
        self.participantsCount = participantsCount
        self.integrations = integrations
        self.pendingActionItems = pendingActionItems
        self.totalActionItems = totalActionItems
        self.actionsPendingExtraction = actionsPendingExtraction
        self.edgeColorHex = edgeColorHex
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(String.self, forKey: .id) ?? UUID().uuidString
        title = try c.decodeIfPresent(String.self, forKey: .title) ?? "Untitled"
        type = try c.decodeIfPresent(MeetingType.self, forKey: .type) ?? .personal
        status = try c.decodeIfPresent(MeetingStatus.self, forKey: .status) ?? .processing
        summary = try c.decodeIfPresent(String.self, forKey: .summary) ?? ""
        startedAt = try c.decodeIfPresent(String.self, forKey: .startedAt) ?? ""
        endedAt = try c.decodeIfPresent(String.self, forKey: .endedAt)
        durationSeconds = try c.decodeIfPresent(Int.self, forKey: .durationSeconds) ?? 0
        participantsCount = try c.decodeIfPresent(Int.self, forKey: .participantsCount) ?? 1
        integrations = try c.decodeIfPresent([IntegrationType].self, forKey: .integrations) ?? [.jira, .slack, .notes]
        pendingActionItems = try c.decodeIfPresent(Int.self, forKey: .pendingActionItems) ?? 0
        totalActionItems = try c.decodeIfPresent(Int.self, forKey: .totalActionItems) ?? pendingActionItems
        actionsPendingExtraction = try c.decodeIfPresent(Bool.self, forKey: .actionsPendingExtraction) ?? false
        edgeColorHex = try c.decodeIfPresent(String.self, forKey: .edgeColorHex)
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

enum VoiceId: String, Codable {
    case A, B, C, D

    var color: Color {
        switch self {
        case .A: KodaColors.brandOrange
        case .B: KodaColors.voiceBlue
        case .C: KodaColors.teal
        case .D: KodaColors.voicePurple
        }
    }

    var label: String {
        "Voice \(rawValue)"
    }
}

struct TextRun: Codable, Identifiable, Equatable {
    var id: String { text + String(isAction ?? false) }
    let text: String
    let isAction: Bool?
}

struct TranscriptBlock: Codable, Identifiable, Equatable {
    var id: String { "\(voice.rawValue)-\(time)-\(runs.first?.text.prefix(12) ?? "")" }
    let voice: VoiceId
    let time: String
    let runs: [TextRun]
}

struct ChatMessage: Identifiable, Equatable {
    enum Role {
        case user
        case koda
    }

    let id: String
    let role: Role
    let text: String
    let timestamp: String
}

struct AskMeetingResponse: Codable {
    let answer: String
}

struct MeetingsListResponse: Codable {
    let meetings: [Meeting]?
    let items: [Meeting]?
    let total: Int?

    var resolvedMeetings: [Meeting] {
        meetings ?? items ?? []
    }
}

struct MeetingDetailResponse: Codable {
    let meeting: Meeting
}

struct TranscriptResponse: Codable {
    let transcript: [TranscriptBlock]
}
