import SwiftData
import Foundation

@Model
final class FocusSession {
    @Attribute(.unique) var id: UUID

    var startedAt: Date
    var plannedDuration: Int
    var contextHourBucket: Int
    var contextDayOfWeek: Int
    var contextSessionsToday: Int
    var contextMinutesSinceLastSession: Int?

    var completed: Bool
    var actualDuration: Int
    var energyReport: Int?
    var interruptions: Int
    var endedAt: Date?

    var reward: Double {
        RewardCalculator.compute(
            completed: completed,
            plannedDuration: plannedDuration,
            actualDuration: actualDuration,
            energyReport: energyReport,
            interruptions: interruptions
        )
    }

    init(plannedDuration: Int, context: FocusContext) {
        self.id = UUID()
        self.startedAt = Date()
        self.plannedDuration = plannedDuration
        self.contextHourBucket = context.hourBucket
        self.contextDayOfWeek = context.dayOfWeek
        self.contextSessionsToday = context.sessionsToday
        self.contextMinutesSinceLastSession = context.minutesSinceLastSession
        self.completed = false
        self.actualDuration = 0
        self.interruptions = 0
    }
}
