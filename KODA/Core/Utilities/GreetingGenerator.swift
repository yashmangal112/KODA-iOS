import Foundation

/// Contextual greeting generator — mirrors `hooks/useGreeting.tsx`.
enum GreetingGenerator {
    struct Result {
        let salutation: String
        let subline: String
    }

    private static let morningGreetings = ["Good morning", "Rise and shine", "Morning"]
    private static let afternoonGreetings = ["Good afternoon", "Hey there", "Good day"]
    private static let eveningGreetings = ["Good evening", "Evening", "Hey"]
    private static let nightGreetings = ["Working late?", "Burning the midnight oil", "Night owl mode"]

    private static let motivationalSuffixes = [
        "Let's make them count.",
        "You're all set.",
        "Ready when you are.",
        "Make every word matter.",
        "KODA has your back."
    ]

    private static let zeroMeetingSublines = [
        "No meetings today. Enjoy the quiet.",
        "Clear schedule ahead.",
        "Free day — no recordings needed."
    ]

    private static let oneMeetingSublines = [
        "Just one meeting. Focus up.",
        "1 meeting on the books."
    ]

    private static let weekendSublines = [
        "It's the weekend — rest up.",
        "Weekend mode. KODA is on standby."
    ]

    static func generate(
        name: String,
        weeklyMeetingCount: Int,
        deviceConnected: Bool,
        date: Date = Date()
    ) -> Result {
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: date)
        let weekday = calendar.component(.weekday, from: date) // 1 = Sun, 7 = Sat
        let isWeekend = weekday == 1 || weekday == 7

        let pool: [String]
        switch hour {
        case 5..<12: pool = morningGreetings
        case 12..<17: pool = afternoonGreetings
        case 17..<21: pool = eveningGreetings
        default: pool = nightGreetings
        }

        // Deterministic selection per day/hour so SwiftUI re-renders stay calm.
        let seed = hour + weekday
        let salutation = "\(pool[seed % pool.count]), \(name)"

        let subline: String
        if isWeekend {
            subline = weekendSublines[seed % weekendSublines.count]
        } else if weeklyMeetingCount == 0 {
            subline = zeroMeetingSublines[seed % zeroMeetingSublines.count]
        } else if weeklyMeetingCount == 1 {
            subline = oneMeetingSublines[seed % oneMeetingSublines.count]
        } else {
            let suffix = motivationalSuffixes[seed % motivationalSuffixes.count]
            let deviceHint = deviceConnected ? "" : " · Connect your device."
            subline = "\(weeklyMeetingCount) meetings this week · \(suffix)\(deviceHint)"
        }

        return Result(salutation: salutation, subline: subline)
    }
}
