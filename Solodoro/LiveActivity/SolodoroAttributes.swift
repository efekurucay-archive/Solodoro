import ActivityKit

struct SolodoroAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var remainingSeconds: Int
        var totalSeconds: Int
        var isPaused: Bool
    }

    var sessionId: String
}
