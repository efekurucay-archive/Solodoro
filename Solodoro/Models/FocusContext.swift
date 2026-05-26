import Foundation

struct FocusContext {
    let hourBucket: Int
    let dayOfWeek: Int
    let sessionsToday: Int
    let minutesSinceLastSession: Int?

    static func current(allSessions: [FocusSession]) -> FocusContext {
        let now = Date()
        let calendar = Calendar.current

        let hour = calendar.component(.hour, from: now)
        let bucket: Int = switch hour {
        case 6..<11: 0
        case 11..<15: 1
        case 15..<19: 2
        default: 3
        }

        let day = calendar.component(.weekday, from: now)

        let todaySessions = allSessions.filter {
            calendar.isDateInToday($0.startedAt)
        }
        let sessionsToday = todaySessions.count + 1

        let lastSession = allSessions.sorted { $0.startedAt > $1.startedAt }.first
        let minutesSinceLast: Int? = {
            guard let last = lastSession, let ended = last.endedAt else { return nil }
            return Int(now.timeIntervalSince(ended) / 60.0)
        }()

        return FocusContext(
            hourBucket: bucket,
            dayOfWeek: day,
            sessionsToday: sessionsToday,
            minutesSinceLastSession: minutesSinceLast
        )
    }
}
