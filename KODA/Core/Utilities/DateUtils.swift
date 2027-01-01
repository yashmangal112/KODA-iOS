import Foundation

/// Date & duration formatting helpers mirroring `helper/utils.ts` from Android.
enum DateUtils {
    private static let isoFormatterWithFractional: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()

    private static let isoFormatter: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime]
        return f
    }()

    static func parseISO(_ value: String?) -> Date? {
        guard let value, !value.isEmpty else { return nil }
        return isoFormatterWithFractional.date(from: value) ?? isoFormatter.date(from: value)
    }

    /// Formats a meeting timestamp into `"Today 3:00 PM · 42 min"`.
    static func buildDateLabel(startedAt: Date?, endedAt: Date? = nil, durationSeconds: Int? = nil) -> String {
        guard let start = startedAt else { return "" }

        let datePart = formatRelativeDay(start)
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "h:mm a"
        let timePart = timeFormatter.string(from: start)

        var durationPart = ""
        if let durationSeconds, durationSeconds > 0 {
            let mins = Int((Double(durationSeconds) / 60.0).rounded())
            durationPart = " · \(mins) min"
        } else if let end = endedAt {
            let mins = Int((end.timeIntervalSince(start) / 60.0).rounded())
            if mins > 0 {
                durationPart = " · \(mins) min"
            }
        }

        return "\(datePart) \(timePart)\(durationPart)"
    }

    /// Formats seconds into `"1h 12m"`, `"42m 10s"`, or `"18s"`.
    static func formatDuration(_ seconds: Int?) -> String {
        guard let seconds, seconds > 0 else { return "0s" }

        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        let secs = seconds % 60

        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }
        if minutes > 0 {
            return "\(minutes)m \(secs)s"
        }
        return "\(secs)s"
    }

    /// Formats a date into `"Today"`, `"Tomorrow"`, or `"Oct 24"` (with year if different).
    static func formatRelativeDay(_ date: Date?) -> String {
        guard let date else { return "" }
        let calendar = Calendar.current

        if calendar.isDateInToday(date) {
            return "Today"
        }
        if calendar.isDateInTomorrow(date) {
            return "Tomorrow"
        }

        let formatter = DateFormatter()
        let sameYear = calendar.isDate(date, equalTo: Date(), toGranularity: .year)
        formatter.dateFormat = sameYear ? "MMM d" : "MMM d, yyyy"
        return formatter.string(from: date)
    }

    /// Formats the relative update time used by `TranscriptPollingIndicator`.
    static func formatRelativeUpdate(_ date: Date) -> String {
        let diff = Int(Date().timeIntervalSince(date))
        if diff < 60 { return "Just now" }
        if diff < 3600 { return "\(diff / 60)m ago" }
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: date)
    }

    /// Returns a short clock timestamp like `"10:15 AM"`.
    static func clockString(_ date: Date = Date()) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: date)
    }
}
