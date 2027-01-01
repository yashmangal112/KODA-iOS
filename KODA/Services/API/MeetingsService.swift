import Foundation

/// Meetings API service — mirrors `services/meetings.js`.
/// In Phase 1 (`AppConfig.useMockData == true`), reads & writes operate on local
/// in-memory mock data so edit, archive, and Ask KODA work end-to-end.
struct MeetingsService {
    private let client: APIClient

    init(client: APIClient = .shared) {
        self.client = client
    }

    struct AskPayload: Encodable {
        let question: String
    }

    struct PatchMeetingPayload: Encodable {
        let title: String
        let summary: String
    }

    func getMeetings(
        filter: MeetingFilter = .all,
        page: Int = 1,
        limit: Int = 20
    ) async throws -> [Meeting] {
        if AppConfig.useMockData {
            try await Task.sleep(nanoseconds: 250_000_000)
            let all = await MockStore.shared.getMeetings()
            switch filter {
            case .all: return all
            case .team: return all.filter { $0.type == .team }
            case .personal: return all.filter { $0.type == .personal }
            }
        }

        let typeFilter: MeetingType? = filter == .all ? nil : (filter == .team ? .team : .personal)
        let response: MeetingsListResponse = try await client.request(
            .meetings(page: page, limit: limit, type: typeFilter)
        )
        return response.resolvedMeetings
    }

    func getMeeting(id: String) async throws -> Meeting {
        if AppConfig.useMockData {
            try await Task.sleep(nanoseconds: 200_000_000)
            if let meeting = await MockStore.shared.getMeeting(id: id) {
                return meeting
            }
            throw APIError.server(statusCode: 404, message: "Meeting not found.", fieldErrors: [:])
        }

        let response: MeetingDetailResponse = try await client.request(.meeting(id: id))
        return response.meeting
    }

    func getMeetingTranscript(id: String) async throws -> [TranscriptBlock] {
        if AppConfig.useMockData {
            try await Task.sleep(nanoseconds: 200_000_000)
            return MockData.transcript(for: id)
        }

        let response: TranscriptResponse = try await client.request(.meetingTranscript(id: id))
        return response.transcript
    }

    func askMeeting(id: String, question: String) async throws -> String {
        if AppConfig.useMockData {
            try await Task.sleep(nanoseconds: 900_000_000)
            return MockData.mockAnswer(for: question, meetingId: id)
        }

        let response: AskMeetingResponse = try await client.request(
            .askMeeting(id: id),
            body: AskPayload(question: question)
        )
        return response.answer
    }

    func patchMeeting(id: String, title: String, summary: String) async throws -> Meeting {
        if AppConfig.useMockData {
            try await Task.sleep(nanoseconds: 350_000_000)
            if let updated = await MockStore.shared.updateMeeting(id: id, title: title, summary: summary) {
                return updated
            }
            throw APIError.server(statusCode: 404, message: "Meeting not found.", fieldErrors: [:])
        }

        let response: MeetingDetailResponse = try await client.request(
            .patchMeeting(id: id),
            body: PatchMeetingPayload(title: title, summary: summary)
        )
        return response.meeting
    }

    func archiveMeeting(id: String) async throws {
        if AppConfig.useMockData {
            try await Task.sleep(nanoseconds: 350_000_000)
            await MockStore.shared.archiveMeeting(id: id)
            return
        }

        try await client.requestVoid(.archiveMeeting(id: id))
    }
}
