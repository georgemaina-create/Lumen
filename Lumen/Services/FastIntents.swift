import AppIntents
import Foundation

/// Siri and Shortcuts actions: "Start a fast in Lumen", "End my fast in Lumen", "How long have I fasted in Lumen".

struct StartFastIntent: AppIntent {
    static var title: LocalizedStringResource = "Start fast"
    static var description = IntentDescription("Starts a fast on your current Lumen plan.")

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let store = FastingStore.shared
        if let fast = store.activeFast {
            return .result(dialog: "You're already fasting. \(fast.elapsed(at: .now).short) so far.")
        }
        store.startFast()
        let plan = store.selectedPlan
        return .result(dialog: "Started your \(FastingPlan.fmt(plan.fastingHours)) hour fast. Good luck!")
    }
}

struct EndFastIntent: AppIntent {
    static var title: LocalizedStringResource = "End fast"
    static var description = IntentDescription("Ends your running fast and saves it to your history.")

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let store = FastingStore.shared
        guard let record = store.endFast() else {
            return .result(dialog: "You don't have a fast running.")
        }
        let goal = record.reachedGoal ? "Goal reached!" : "That's \(Int(record.hours / max(record.targetHours, 0.1) * 100))% of your goal."
        return .result(dialog: "Saved a \(record.duration.short) fast. \(goal) You reached \(record.deepestStage.name).")
    }
}

struct FastStatusIntent: AppIntent {
    static var title: LocalizedStringResource = "Fast status"
    static var description = IntentDescription("Tells you how long you've fasted and your current body stage.")

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let store = FastingStore.shared
        guard let fast = store.activeFast else {
            if let end = store.eatingWindowEnd {
                return .result(dialog: "You're not fasting. Your eating window closes at \(end.timeLabel).")
            }
            return .result(dialog: "You're not fasting right now.")
        }
        let elapsed = fast.elapsed(at: .now)
        let stage = FastingStage.stage(at: elapsed / 3600)
        let left = fast.targetEnd.timeIntervalSinceNow
        let goal = left > 0 ? "\(left.short) to your goal." : "You've passed your goal."
        return .result(dialog: "You've fasted \(elapsed.short) and you're in \(stage.name). \(goal)")
    }
}

struct LumenShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(intent: StartFastIntent(),
                    phrases: ["Start a fast in \(.applicationName)", "Start fasting with \(.applicationName)"],
                    shortTitle: "Start fast", systemImageName: "play.circle")
        AppShortcut(intent: EndFastIntent(),
                    phrases: ["End my fast in \(.applicationName)", "Stop fasting in \(.applicationName)"],
                    shortTitle: "End fast", systemImageName: "stop.circle")
        AppShortcut(intent: FastStatusIntent(),
                    phrases: ["How long have I fasted in \(.applicationName)", "Fast status in \(.applicationName)"],
                    shortTitle: "Fast status", systemImageName: "timer")
    }
}
