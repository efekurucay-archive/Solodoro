import Foundation

final class ThompsonSampler {
    private let arms: [Int]
    private let sessions: [FocusSession]
    private let context: FocusContext
    private let minContextSessions = 3

    init(arms: [Int], sessions: [FocusSession], context: FocusContext) {
        self.arms = arms
        self.sessions = sessions
        self.context = context
    }

    func pickArm() -> Int {
        var bestArm = arms[0]
        var bestSample = -Double.infinity

        for arm in arms {
            let (alpha, beta) = posteriorParams(forArm: arm)
            let sample = RandomSampling.beta(alpha: alpha, beta: beta)
            if sample > bestSample {
                bestSample = sample
                bestArm = arm
            }
        }
        return bestArm
    }

    private func posteriorParams(forArm arm: Int) -> (alpha: Double, beta: Double) {
        let contextSpecific = sessions.filter {
            $0.plannedDuration == arm && $0.contextHourBucket == context.hourBucket
        }

        let pool = contextSpecific.count >= minContextSessions
            ? contextSpecific
            : sessions.filter { $0.plannedDuration == arm }

        var alpha = 1.0
        var beta = 1.0

        for session in pool {
            alpha += session.reward
            beta += (1.0 - session.reward)
        }

        return (alpha, beta)
    }
}
