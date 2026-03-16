import Foundation
import UserNotifications

enum DailyReminderScheduler {
    private static let identifier = "daily-check-in-reminder"

    static func sync(enabled: Bool, hour: Int, minute: Int) async throws {
        let center = UNUserNotificationCenter.current()

        if !enabled {
            center.removePendingNotificationRequests(withIdentifiers: [identifier])
            return
        }

        let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
        guard granted else {
            throw ReminderError.notificationsNotAllowed
        }

        center.removePendingNotificationRequests(withIdentifiers: [identifier])

        var components = DateComponents()
        components.hour = hour
        components.minute = minute

        let content = UNMutableNotificationContent()
        content.title = "Daily check-in"
        content.body = "Take a moment to note how recovery feels today."
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        )

        try await center.add(request)
    }
}

enum ReminderError: LocalizedError {
    case notificationsNotAllowed

    var errorDescription: String? {
        switch self {
        case .notificationsNotAllowed:
            return "Profile saved, but daily reminders could not be turned on because notification permission was not granted."
        }
    }
}
