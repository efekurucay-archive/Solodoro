import Foundation

struct Recommendation {
    let duration: Int
    let phase: EnginePhase
    let explanation: String
}

enum EnginePhase {
    case coldStart, exploration, personalization
}

final class AdaptiveEngine {
    private let sessions: [FocusSession]
    private let context: FocusContext
    private let arms: [Int] = [15, 20, 25, 30, 35, 40, 45]

    init(sessions: [FocusSession], context: FocusContext) {
        self.sessions = sessions.filter { $0.endedAt != nil }
        self.context = context
    }

    func recommendDuration() -> Recommendation {
        let validSessionCount = sessions.count

        if validSessionCount < 10 {
            return Recommendation(
                duration: 25,
                phase: .coldStart,
                explanation: String(localized: "home_phase_cold_start")
            )
        }

        if validSessionCount < 50 {
            let ucb = UCBSampler(arms: arms, sessions: sessions)
            let arm = ucb.pickArm()
            return Recommendation(
                duration: arm,
                phase: .exploration,
                explanation: String(localized: "home_phase_exploration \(arm)")
            )
        }

        let ts = ThompsonSampler(arms: arms, sessions: sessions, context: context)
        let arm = ts.pickArm()
        let explanation = explanationFor(arm: arm)
        return Recommendation(
            duration: arm,
            phase: .personalization,
            explanation: explanation
        )
    }

    private func explanationFor(arm: Int) -> String {
        let bucketName = bucketLabel(context.hourBucket)
        let bucketSessions = sessions.filter { $0.contextHourBucket == context.hourBucket }
        guard bucketSessions.count >= 5 else {
            return String(localized: "Senin için \(arm) dakika öneriyorum.")
        }

        let armSessions = bucketSessions.filter { $0.plannedDuration == arm }
        if !armSessions.isEmpty {
            let avgReward = armSessions.map(\.reward).reduce(0, +) / Double(armSessions.count)
            let percentage = Int(avgReward * 100)
            return String(localized: "home_phase_personalization_bucket \(bucketName) \(arm) \(percentage)")
        }
        return String(localized: "\(bucketName) için \(arm) dakika deniyorum.")
    }

    private func bucketLabel(_ bucket: Int) -> String {
        switch bucket {
        case 0: String(localized: "bucket_morning")
        case 1: String(localized: "bucket_midday")
        case 2: String(localized: "bucket_afternoon")
        default: String(localized: "bucket_evening")
        }
    }
}
