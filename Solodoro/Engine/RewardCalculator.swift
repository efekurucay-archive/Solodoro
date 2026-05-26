import Foundation

enum RewardCalculator {
    static func compute(
        completed: Bool,
        plannedDuration: Int,
        actualDuration: Int,
        energyReport: Int?,
        interruptions: Int
    ) -> Double {
        let completionScore: Double
        if completed {
            completionScore = 1.0
        } else if plannedDuration > 0 {
            let ratio = min(Double(actualDuration) / Double(plannedDuration), 1.0)
            completionScore = ratio * 0.5
        } else {
            completionScore = 0.0
        }

        let energyScore = Double(energyReport ?? 2) / 4.0
        let interruptionScore = 1.0 - (min(Double(interruptions), 5.0) / 5.0)

        return 0.5 * completionScore + 0.3 * energyScore + 0.2 * interruptionScore
    }
}
