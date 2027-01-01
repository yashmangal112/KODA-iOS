import Foundation

/// Personal audio recording upload service — mirrors `services/recordings.js`.
struct RecordingsService {
    private let client: APIClient

    init(client: APIClient = .shared) {
        self.client = client
    }

    struct UploadRecordingResponse: Codable {
        let meetingId: String?
        let status: String?

        enum CodingKeys: String, CodingKey {
            case meetingId = "meeting_id"
            case status
        }
    }

    func uploadPersonalRecording(
        audioData: Data,
        fileName: String = "recording.m4a",
        mimeType: String = "audio/m4a",
        title: String? = nil
    ) async throws -> UploadRecordingResponse {
        if AppConfig.useMockData {
            try await Task.sleep(nanoseconds: 800_000_000)
            return UploadRecordingResponse(meetingId: "mock-rec-\(Int(Date().timeIntervalSince1970))", status: "processing")
        }

        var extraFields: [String: String] = [:]
        if let title, !title.isEmpty {
            extraFields["title"] = title
        }

        return try await client.uploadMultipart(
            .uploadPersonalRecording,
            fileData: audioData,
            fileName: fileName,
            mimeType: mimeType,
            fieldName: "file",
            extraFields: extraFields
        )
    }
}
