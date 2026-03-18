import Foundation
import UserNotifications

struct NotificationService {
    static func requestAuthorization() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .badge, .sound])
        } catch {
            return false
        }
    }

    static func scheduleReminders(for task: MoveTask) {
        guard let dueDate = task.absoluteDueDate else { return }
        guard task.status != .completed, task.status != .skipped else { return }

        let center = UNUserNotificationCenter.current()
        let offsets = [-3, -1, 0]

        for offset in offsets {
            let reminderDate = dueDate.adding(days: offset)
            if reminderDate < Date() { continue }

            let content = UNMutableNotificationContent()
            content.title = "引っ越しタスクの期限が近づいています"
            content.body = "\(task.title)（期限: \(dueDate.shortJapaneseDate)）"
            content.sound = .default

            let triggerDate = Calendar.current.dateComponents(
                [.year, .month, .day, .hour, .minute],
                from: reminderDate
            )
            let trigger = UNCalendarNotificationTrigger(dateMatching: triggerDate, repeats: false)
            let request = UNNotificationRequest(
                identifier: "\(task.id)_\(offset)",
                content: content,
                trigger: trigger
            )
            center.add(request)
        }
    }

    static func rescheduleAll(tasks: [MoveTask]) {
        cancelAll()
        for task in tasks {
            scheduleReminders(for: task)
        }
    }

    static func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}

