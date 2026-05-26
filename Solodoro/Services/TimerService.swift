import UIKit

@Observable
final class TimerService {
    enum State: Equatable {
        case idle
        case running
        case paused
        case completed
    }

    private(set) var state: State = .idle
    private(set) var remainingSeconds: Int = 0
    private(set) var totalSeconds: Int = 0
    private(set) var interruptions: Int = 0
    private(set) var elapsedSeconds: Int = 0

    private var timer: Timer?
    private var backgroundDate: Date?
    private var targetEndDate: Date?

    var progress: Double {
        guard totalSeconds > 0 else { return 0 }
        return 1.0 - (Double(remainingSeconds) / Double(totalSeconds))
    }

    var formattedRemaining: String {
        let minutes = remainingSeconds / 60
        let seconds = remainingSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    func start(durationMinutes: Int) {
        totalSeconds = durationMinutes * 60
        remainingSeconds = totalSeconds
        elapsedSeconds = 0
        interruptions = 0
        state = .running
        targetEndDate = Date().addingTimeInterval(Double(totalSeconds))
        startTimer()
        setupNotifications()
    }

    func pause() {
        guard state == .running else { return }
        state = .paused
        stopTimer()
        targetEndDate = nil
    }

    func resume() {
        guard state == .paused else { return }
        state = .running
        targetEndDate = Date().addingTimeInterval(Double(remainingSeconds))
        startTimer()
    }

    func stop() {
        stopTimer()
        state = .idle
        targetEndDate = nil
    }

    private func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.tick()
        }
        RunLoop.current.add(timer!, forMode: .common)
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func tick() {
        guard state == .running else { return }

        if let target = targetEndDate {
            remainingSeconds = max(0, Int(target.timeIntervalSinceNow.rounded(.up)))
            elapsedSeconds = totalSeconds - remainingSeconds
        }

        if remainingSeconds <= 0 {
            remainingSeconds = 0
            elapsedSeconds = totalSeconds
            state = .completed
            stopTimer()
            HapticsService.success()
        }
    }

    private func setupNotifications() {
        NotificationCenter.default.addObserver(
            forName: UIApplication.didEnterBackgroundNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.handleBackground()
        }

        NotificationCenter.default.addObserver(
            forName: UIApplication.willEnterForegroundNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.handleForeground()
        }
    }

    private func handleBackground() {
        guard state == .running else { return }
        backgroundDate = Date()
        stopTimer()
    }

    private func handleForeground() {
        guard state == .running, let target = targetEndDate else { return }
        backgroundDate = nil

        if target.timeIntervalSinceNow <= 0 {
            remainingSeconds = 0
            elapsedSeconds = totalSeconds
            state = .completed
            HapticsService.success()
        } else {
            remainingSeconds = max(0, Int(target.timeIntervalSinceNow.rounded(.up)))
            elapsedSeconds = totalSeconds - remainingSeconds
            startTimer()
        }

        if interruptions < 5 {
            interruptions += 1
        }
    }

    deinit {
        stopTimer()
        NotificationCenter.default.removeObserver(self)
    }
}
