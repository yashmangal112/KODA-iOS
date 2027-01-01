import Foundation

/// Rich Phase 1 dummy data matching every KODA screen and edge case
/// (live recording, processing, done, archived, team, personal, devices, integrations).
enum MockData {
    static let currentUser = UserProfile(
        id: "user-001",
        name: "Rahul Sharma",
        email: "rahul@koda.ai",
        avatarUrl: nil
    )

    static let initialIntegrations: [AppIntegration] = [
        AppIntegration(id: "jira", label: "Jira", systemIcon: "checklist", connected: true),
        AppIntegration(id: "slack", label: "Slack", systemIcon: "bubble.left.and.bubble.right.fill", connected: true),
        AppIntegration(id: "notes", label: "Notion", systemIcon: "doc.text.fill", connected: false)
    ]

    static let initialDevices: [KodaDevice] = [
        KodaDevice(
            id: "dev-active-1",
            deviceId: "koda-esp32-01",
            deviceToken: "tok_studio_01",
            deviceName: "KODA Pro - Office",
            batteryLevel: 84,
            lastSeen: ISO8601DateFormatter().string(from: Date().addingTimeInterval(-300)),
            distance: 1.5,
            isCurrentlyPaired: true
        ),
        KodaDevice(
            id: "dev-prev-1",
            deviceId: "koda-esp32-02",
            deviceToken: "tok_conf_b",
            deviceName: "KODA Room B",
            batteryLevel: 62,
            lastSeen: ISO8601DateFormatter().string(from: Date().addingTimeInterval(-172_800)),
            distance: 6.0,
            isCurrentlyPaired: false
        )
    ]

    static let nearbyDevices: [KodaDevice] = [
        KodaDevice(
            id: "near-1",
            deviceId: "koda-esp32-03",
            deviceToken: "tok_studio_4",
            deviceName: "KODA Studio 4",
            batteryLevel: 95,
            lastSeen: ISO8601DateFormatter().string(from: Date()),
            distance: 2.0,
            isCurrentlyPaired: false
        ),
        KodaDevice(
            id: "near-2",
            deviceId: "koda-esp32-04",
            deviceToken: "tok_2024_a",
            deviceName: "KODA 2024_A",
            batteryLevel: 48,
            lastSeen: ISO8601DateFormatter().string(from: Date()),
            distance: 5.0,
            isCurrentlyPaired: false
        )
    ]

    static func initialMeetings() -> [Meeting] {
        let now = Date()
        let iso = ISO8601DateFormatter()
        return [
            Meeting(
                id: "mtg-101",
                title: "Customer onboarding call",
                type: .team,
                status: .recording,
                summary: "Walking through KODA room setup, WiFi provisioning, and automated Jira/Slack action sync.",
                startedAt: iso.string(from: now.addingTimeInterval(-492)),
                durationSeconds: 492,
                participantsCount: 3,
                integrations: [.jira, .slack, .notes],
                pendingActionItems: 0,
                totalActionItems: 0,
                edgeColorHex: "#FF5C3A"
            ),
            Meeting(
                id: "mtg-102",
                title: "Vendor call: display panels",
                type: .team,
                status: .processing,
                summary: "Comparing OLED panel brightness, power draw, and MOQ pricing for the next hardware batch.",
                startedAt: iso.string(from: now.addingTimeInterval(-25 * 60)),
                durationSeconds: 18 * 60,
                participantsCount: 2,
                integrations: [.jira, .slack],
                pendingActionItems: 2,
                totalActionItems: 2,
                actionsPendingExtraction: true,
                edgeColorHex: "#4F83F5"
            ),
            Meeting(
                id: "mtg-103",
                title: "Product roadmap sync",
                type: .team,
                status: .done,
                summary: "Prioritizing Jira smart cache refresh, WebSocket transcript streaming polish, and enterprise SSO.",
                startedAt: iso.string(from: now.addingTimeInterval(-53 * 60)),
                durationSeconds: 24 * 60,
                participantsCount: 3,
                integrations: [.jira, .slack, .notes],
                pendingActionItems: 3,
                totalActionItems: 3,
                edgeColorHex: "#19E3A0"
            ),
            Meeting(
                id: "mtg-104",
                title: "Board review",
                type: .team,
                status: .done,
                summary: "Quarterly hardware milestone review, pilot customer retention metrics, and Q1 hiring plan.",
                startedAt: iso.string(from: now.addingTimeInterval(-20 * 3600)),
                durationSeconds: 52 * 60,
                participantsCount: 3,
                integrations: [.jira, .notes],
                pendingActionItems: 5,
                totalActionItems: 5,
                edgeColorHex: "#B07AF0"
            ),
            Meeting(
                id: "mtg-105",
                title: "1:1 with Priya",
                type: .personal,
                status: .done,
                summary: "Career growth check-in, design system ownership, and iOS companion polish timeline.",
                startedAt: iso.string(from: now.addingTimeInterval(-2 * 86_400)),
                durationSeconds: 21 * 60,
                participantsCount: 2,
                integrations: [.notes],
                pendingActionItems: 0,
                totalActionItems: 0,
                edgeColorHex: "#F472B6"
            ),
            Meeting(
                id: "mtg-106",
                title: "Hiring panel sync",
                type: .team,
                status: .done,
                summary: "Debrief on senior embedded firmware candidates and ESP32-S3 audio pipeline experience.",
                startedAt: iso.string(from: now.addingTimeInterval(-3 * 86_400)),
                durationSeconds: 38 * 60,
                participantsCount: 3,
                integrations: [.slack, .notes],
                pendingActionItems: 2,
                totalActionItems: 2,
                edgeColorHex: "#E6B73C"
            ),
            Meeting(
                id: "mtg-107",
                title: "Personal founder voice note",
                type: .personal,
                status: .done,
                summary: "Ideas for App Store launch onboarding copy, demo video pacing, and unboxing experience.",
                startedAt: iso.string(from: now.addingTimeInterval(-4 * 86_400)),
                durationSeconds: 11 * 60 + 24,
                participantsCount: 1,
                integrations: [.notes],
                pendingActionItems: 1,
                totalActionItems: 1,
                edgeColorHex: "#4F83F5"
            ),
            Meeting(
                id: "mtg-108",
                title: "Supplier kickoff — Enclosure v2",
                type: .team,
                status: .done,
                summary: "Discussed anodized aluminum tolerances and matte black polycarbonate prototype lead times.",
                startedAt: iso.string(from: now.addingTimeInterval(-6 * 86_400)),
                durationSeconds: 34 * 60,
                participantsCount: 3,
                integrations: [.slack],
                pendingActionItems: 4,
                totalActionItems: 4,
                edgeColorHex: "#19E3A0"
            )
        ]
    }

    static func transcript(for meetingId: String) -> [TranscriptBlock] {
        switch meetingId {
        case "mtg-103":
            return [
                TranscriptBlock(
                    voice: .A,
                    time: "9:14 AM",
                    runs: [
                        TextRun(text: "Quick memo after testing the prototype in the conference room. Audio clarity across four meters is genuinely impressive.", isAction: false)
                    ]
                ),
                TranscriptBlock(
                    voice: .A,
                    time: "9:16 AM",
                    runs: [
                        TextRun(text: "For the launch video, let's ", isAction: false),
                        TextRun(text: "script a 45-second unboxing and room placement demo", isAction: true),
                        TextRun(text: " that shows Jira tickets appearing live right after End Meeting is tapped.", isAction: false)
                    ]
                )
            ]
        default:
            return [
                TranscriptBlock(
                    voice: .A,
                    time: "10:02 AM",
                    runs: [
                        TextRun(text: "Good morning everyone. Let's look at the Q4 roadmap. We need to prioritize the OLED display integration for the next prototype batch.", isAction: false)
                    ]
                ),
                TranscriptBlock(
                    voice: .B,
                    time: "10:04 AM",
                    runs: [
                        TextRun(text: "Agreed. However, we're still waiting on the thermal dissipation reports. Sarah, can you ", isAction: false),
                        TextRun(text: "reach out to the hardware engineering team", isAction: true),
                        TextRun(text: " by Friday?", isAction: false)
                    ]
                ),
                TranscriptBlock(
                    voice: .A,
                    time: "10:05 AM",
                    runs: [
                        TextRun(text: "I'll handle that. Also, Mark mentioned we should ", isAction: false),
                        TextRun(text: "update the firmware documentation", isAction: true),
                        TextRun(text: " to reflect the new API endpoints before the beta launch.", isAction: false)
                    ]
                ),
                TranscriptBlock(
                    voice: .C,
                    time: "10:12 AM",
                    runs: [
                        TextRun(text: "The documentation is almost done. I just need the final specs for the low-power mode transition. Once that's in, we're good to go.", isAction: false)
                    ]
                ),
                TranscriptBlock(
                    voice: .B,
                    time: "10:15 AM",
                    runs: [
                        TextRun(text: "Excellent. Let's ", isAction: false),
                        TextRun(text: "schedule a follow-up for next Tuesday", isAction: true),
                        TextRun(text: " to review the thermal findings and documentation progress.", isAction: false)
                    ]
                )
            ]
        }
    }

    static func actionItems(for meetingId: String) -> [ActionItem] {
        [
            ActionItem(
                id: "\(meetingId)-a1",
                title: "Reach out to the hardware engineering team for thermal reports",
                owner: "Sarah (Voice B)",
                dueLabel: "Due Friday",
                destination: .jira,
                completed: false
            ),
            ActionItem(
                id: "\(meetingId)-a2",
                title: "Update firmware documentation with new API endpoints",
                owner: "Marcus (Voice A)",
                dueLabel: "Before beta",
                destination: .notes,
                completed: false
            ),
            ActionItem(
                id: "\(meetingId)-a3",
                title: "Schedule Tuesday follow-up on thermal findings & docs",
                owner: "Voice B",
                dueLabel: "Next Tuesday",
                destination: .slack,
                completed: false
            )
        ]
    }

    static func mockAnswer(for question: String, meetingId: String) -> String {
        let lower = question.lowercased()
        if lower.contains("action") || lower.contains("task") {
            return "Here are the 3 action items captured in this meeting:\n\n1. Reach out to hardware engineering for thermal dissipation reports (by Friday).\n2. Update firmware documentation with the new API endpoints (before beta).\n3. Schedule a follow-up next Tuesday to review progress."
        }
        if lower.contains("who") || lower.contains("owner") {
            return "• Sarah (Voice B) owns the thermal report outreach.\n• Marcus (Voice A) is handling firmware documentation updates.\n• Voice C is finalizing low-power mode transition specs."
        }
        if lower.contains("decision") || lower.contains("decide") {
            return "The team aligned on prioritizing OLED display integration for the next prototype batch and gating the beta launch on updated firmware docs and thermal findings."
        }
        if lower.contains("summar") {
            return "This meeting focused on Q4 prototype readiness. Key topics were OLED display integration, pending thermal reports, firmware API documentation, and low-power mode transition specs. A follow-up review is planned for next Tuesday."
        }
        return "Based on the transcript, the team is focused on shipping the next prototype batch with OLED integration and finalized low-power specs. Let me know if you want the action items, owners, or a quick summary."
    }
}

/// Thread-safe in-memory store used during Phase 1 (`AppConfig.useMockData == true`)
/// so mutations (edit title, archive, pair device, reset device) persist during a session.
actor MockStore {
    static let shared = MockStore()

    private var meetings: [Meeting] = MockData.initialMeetings()
    private var devices: [KodaDevice] = MockData.initialDevices
    private var nearby: [KodaDevice] = MockData.nearbyDevices

    func getMeetings() -> [Meeting] {
        meetings
    }

    func getMeeting(id: String) -> Meeting? {
        meetings.first { $0.id == id }
    }

    func updateMeeting(id: String, title: String, summary: String) -> Meeting? {
        guard let index = meetings.firstIndex(where: { $0.id == id }) else { return nil }
        meetings[index].title = title
        meetings[index].summary = summary
        return meetings[index]
    }

    func archiveMeeting(id: String) {
        guard let index = meetings.firstIndex(where: { $0.id == id }) else { return }
        meetings[index].status = .archived
    }

    func getAllDevices() -> [KodaDevice] {
        devices
    }

    func getNearbyDevices() -> [KodaDevice] {
        nearby
    }

    func getActivePairedDevice() -> KodaDevice? {
        devices.first { $0.isCurrentlyPaired }
    }

    func pairDevice(token: String, label: String) {
        for index in devices.indices {
            devices[index].isCurrentlyPaired = false
        }

        if let existingIndex = devices.firstIndex(where: { $0.deviceToken == token }) {
            devices[existingIndex].isCurrentlyPaired = true
            devices[existingIndex].lastSeen = ISO8601DateFormatter().string(from: Date())
            return
        }

        if let nearbyIndex = nearby.firstIndex(where: { $0.deviceToken == token }) {
            var matched = nearby[nearbyIndex]
            matched.isCurrentlyPaired = true
            matched.lastSeen = ISO8601DateFormatter().string(from: Date())
            devices.insert(matched, at: 0)
            return
        }

        devices.insert(
            KodaDevice(
                id: UUID().uuidString,
                deviceToken: token,
                deviceName: label,
                batteryLevel: 88,
                lastSeen: ISO8601DateFormatter().string(from: Date()),
                distance: 1.0,
                isCurrentlyPaired: true
            ),
            at: 0
        )
    }

    func resetActiveDevice() {
        for index in devices.indices {
            devices[index].isCurrentlyPaired = false
        }
    }
}
