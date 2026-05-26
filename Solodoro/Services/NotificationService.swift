import UserNotifications

final class NotificationService {

    static let shared = NotificationService()
    private init() {}

    func requestPermission() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound])
        } catch {
            return false
        }
    }

    func scheduleSessionComplete(in seconds: TimeInterval, durationMinutes: Int) {
        let content = UNMutableNotificationContent()
        content.title = String(localized: "notification_session_complete_title")
        content.body = String(localized: "notification_session_complete_body \(durationMinutes)")
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(seconds, 1), repeats: false)
        let request = UNNotificationRequest(identifier: "session_complete", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    func scheduleBreakComplete(in seconds: TimeInterval) {
        let content = UNMutableNotificationContent()
        content.title = String(localized: "notification_break_complete_title")
        content.body = String(localized: "notification_break_complete_body")
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(seconds, 1), repeats: false)
        let request = UNNotificationRequest(identifier: "break_complete", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}
