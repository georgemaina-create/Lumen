import Foundation
import UserNotifications

/// Local notifications for stage changes, goal reached and the eating window closing.
/// Everything is scheduled up front, so it works even when the app is closed.
final class NotificationManager {
    static let shared = NotificationManager()
    private let center = UNUserNotificationCenter.current()
    private let fastPrefix = "lumen.fast."
    private let eatingID = "lumen.eating.end"

    func requestPermission() {
        center.requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    func scheduleFastNotifications(for fast: ActiveFast, store: FastingStore) {
        cancelFastNotifications()
        center.removePendingNotificationRequests(withIdentifiers: [eatingID])

        if store.notifyStages {
            for stage in FastingStage.all where stage.startHour > 0 {
                let date = fast.start.addingTimeInterval(stage.startHour * 3600)
                // Only stages reached before (or shortly after) the goal.
                guard date > .now, stage.startHour <= fast.targetHours + 0.01 else { continue }
                schedule(id: fastPrefix + "stage.\(stage.id)",
                         title: "\(stage.name) · \(FastingPlan.fmt(stage.startHour))h",
                         body: stage.headline + ". " + (stage.happening.first ?? ""),
                         at: date)
            }
        }

        if store.notifyGoal, fast.targetEnd > .now {
            schedule(id: fastPrefix + "goal",
                     title: "Goal reached 🎉",
                     body: "You completed \(FastingPlan.fmt(fast.targetHours)) hours. End your fast when you're ready.",
                     at: fast.targetEnd)
        }
    }

    func scheduleEatingWindowEnd(at date: Date) {
        guard date > .now else { return }
        let warn = date.addingTimeInterval(-30 * 60)
        schedule(id: eatingID, title: "Eating window closes soon",
                 body: "30 minutes left. Have your last meal and start your next fast.",
                 at: warn > .now ? warn : date)
    }

    func cancelFastNotifications() {
        // IDs are fixed, so remove them directly (synchronously) before re-scheduling.
        let ids = FastingStage.all.map { fastPrefix + "stage.\($0.id)" } + [fastPrefix + "goal"]
        center.removePendingNotificationRequests(withIdentifiers: ids)
    }

    func cancelAll() {
        center.removeAllPendingNotificationRequests()
    }

    private func schedule(id: String, title: String, body: String, at date: Date) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(1, date.timeIntervalSinceNow), repeats: false)
        center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }
}
