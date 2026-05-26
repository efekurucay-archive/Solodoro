import Foundation

final class UCBSampler {
    private let arms: [Int]
    private let sessions: [FocusSession]

    init(arms: [Int], sessions: [FocusSession]) {
        self.arms = arms
        self.sessions = sessions
    }

    func pickArm() -> Int {
        let totalSessions = sessions.count

        for arm in arms {
            let armSessions = sessions.filter { $0.plannedDuration == arm }
            if armSessions.isEmpty {
                return arm
            }
        }

        var bestArm = arms[0]
        var bestUCB = -Double.infinity

        for arm in arms {
            let armSessions = sessions.filter { $0.plannedDuration == arm }
            let meanReward = armSessions.map(\.reward).reduce(0, +) / Double(armSessions.count)
            let exploration = sqrt(2.0 * log(Double(totalSessions)) / Double(armSessions.count))
            let ucb = meanReward + exploration

            if ucb > bestUCB {
                bestUCB = ucb
                bestArm = arm
            }
        }

        return bestArm
    }
}
