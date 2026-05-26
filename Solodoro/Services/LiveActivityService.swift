import ActivityKit
import Foundation

final class LiveActivityService {
    private var activity: Activity<SolodoroAttributes>?

    func start(sessionId: String, totalSeconds: Int) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }

        let attributes = SolodoroAttributes(sessionId: sessionId)
        let state = SolodoroAttributes.ContentState(
            remainingSeconds: totalSeconds,
            totalSeconds: totalSeconds,
            isPaused: false
        )

        do {
            activity = try Activity.request(
                attributes: attributes,
                content: .init(state: state, staleDate: nil),
                pushType: nil
            )
        } catch {
            // Live Activity not available
        }
    }

    func update(remainingSeconds: Int, totalSeconds: Int, isPaused: Bool) {
        let state = SolodoroAttributes.ContentState(
            remainingSeconds: remainingSeconds,
            totalSeconds: totalSeconds,
            isPaused: isPaused
        )
        Task {
            await activity?.update(.init(state: state, staleDate: nil))
        }
    }

    func end() {
        let finalState = SolodoroAttributes.ContentState(
            remainingSeconds: 0,
            totalSeconds: 0,
            isPaused: false
        )
        Task {
            await activity?.end(.init(state: finalState, staleDate: nil), dismissalPolicy: .immediate)
        }
        activity = nil
    }
}
