import Foundation
import Observation

/// Tracks stale meetings list/detail entries — mirrors `contexts/MeetingInvalidationContext.tsx`.
@Observable
@MainActor
final class MeetingInvalidationStore {
    private var dirtyKeys: Set<String> = []

    func markDirty(meetingId: String? = nil) {
        if let meetingId {
            dirtyKeys.insert(meetingId)
        }
        dirtyKeys.insert("list")
    }

    func consumeDirty(meetingId: String? = nil) -> Bool {
        let key = meetingId ?? "list"
        if dirtyKeys.contains(key) {
            dirtyKeys.remove(key)
            return true
        }
        return false
    }
}
