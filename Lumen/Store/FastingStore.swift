import Foundation
import Observation
import WidgetKit

/// Everything the app saves, written to one JSON file on device.
private struct Snapshot: Codable {
    var activeFast: ActiveFast?
    var history: [FastRecord] = []
    var selectedPlanID: String = FastingPlan.default.id
    var customPlans: [FastingPlan] = []
    var weeklyFastDays: Set<Int> = [2, 5] // Calendar weekdays: 1 = Sunday … 7 = Saturday
    var notifyStages = true
    var notifyGoal = true
    var notifyEatingWindow = true
    var liveActivity = true
    var hasOnboarded = false

    init() {}

    /// Every key is optional, so files saved by older versions still load after new settings are added.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let d = Snapshot()
        activeFast = try c.decodeIfPresent(ActiveFast.self, forKey: .activeFast)
        history = try c.decodeIfPresent([FastRecord].self, forKey: .history) ?? d.history
        selectedPlanID = try c.decodeIfPresent(String.self, forKey: .selectedPlanID) ?? d.selectedPlanID
        customPlans = try c.decodeIfPresent([FastingPlan].self, forKey: .customPlans) ?? d.customPlans
        weeklyFastDays = try c.decodeIfPresent(Set<Int>.self, forKey: .weeklyFastDays) ?? d.weeklyFastDays
        notifyStages = try c.decodeIfPresent(Bool.self, forKey: .notifyStages) ?? d.notifyStages
        notifyGoal = try c.decodeIfPresent(Bool.self, forKey: .notifyGoal) ?? d.notifyGoal
        notifyEatingWindow = try c.decodeIfPresent(Bool.self, forKey: .notifyEatingWindow) ?? d.notifyEatingWindow
        liveActivity = try c.decodeIfPresent(Bool.self, forKey: .liveActivity) ?? d.liveActivity
        hasOnboarded = try c.decodeIfPresent(Bool.self, forKey: .hasOnboarded) ?? d.hasOnboarded
    }
}

@Observable
final class FastingStore {
    /// The one store the app, Siri and Shortcuts all share.
    static let shared = FastingStore()

    var activeFast: ActiveFast? { didSet { save() } }
    var history: [FastRecord] { didSet { save() } }
    var selectedPlanID: String { didSet { save() } }
    var customPlans: [FastingPlan] { didSet { save() } }
    var weeklyFastDays: Set<Int> { didSet { save() } }
    var notifyStages: Bool { didSet { save() } }
    var notifyGoal: Bool { didSet { save() } }
    var notifyEatingWindow: Bool { didSet { save() } }
    var liveActivity: Bool { didSet { save() } }
    var hasOnboarded: Bool { didSet { save() } }

    @ObservationIgnored private let url: URL
    @ObservationIgnored private var loading = true
    @ObservationIgnored private var lastWidgetState: WidgetState?

    init(fileName: String = "lumen.json") {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        url = dir.appendingPathComponent(fileName)

        let snap = (try? Data(contentsOf: url)).flatMap { try? JSONDecoder().decode(Snapshot.self, from: $0) } ?? Snapshot()
        activeFast = snap.activeFast
        history = snap.history
        selectedPlanID = snap.selectedPlanID
        customPlans = snap.customPlans
        weeklyFastDays = snap.weeklyFastDays
        notifyStages = snap.notifyStages
        notifyGoal = snap.notifyGoal
        notifyEatingWindow = snap.notifyEatingWindow
        liveActivity = snap.liveActivity
        hasOnboarded = snap.hasOnboarded
        loading = false
        refreshExternal()
    }

    private func save() {
        guard !loading else { return }
        var snap = Snapshot()
        snap.activeFast = activeFast
        snap.history = history
        snap.selectedPlanID = selectedPlanID
        snap.customPlans = customPlans
        snap.weeklyFastDays = weeklyFastDays
        snap.notifyStages = notifyStages
        snap.notifyGoal = notifyGoal
        snap.notifyEatingWindow = notifyEatingWindow
        snap.liveActivity = liveActivity
        snap.hasOnboarded = hasOnboarded
        if let data = try? JSONEncoder().encode(snap) {
            try? data.write(to: url, options: .atomic)
        }
        refreshExternal()
    }

    /// Bring the widgets and the Lock Screen live timer up to date.
    /// Also called when the app comes to the foreground, so the live timer shows the current stage.
    func refreshExternal() {
        let plan = selectedPlan
        let state = WidgetState(activeFast: activeFast, planName: plan.name, planRatio: plan.ratioLabel,
                                planHours: plan.fastingHours, eatingWindowEnd: eatingWindowEnd)
        if state != lastWidgetState {
            lastWidgetState = state
            state.save()
            WidgetCenter.shared.reloadAllTimelines()
        }
        LiveActivityManager.sync(with: activeFast, enabled: liveActivity)
    }

    // MARK: Plans

    var allPlans: [FastingPlan] { FastingPlan.presets + customPlans }

    var selectedPlan: FastingPlan {
        allPlans.first { $0.id == selectedPlanID } ?? .default
    }

    func addCustomPlan(_ plan: FastingPlan) {
        if let i = customPlans.firstIndex(where: { $0.id == plan.id }) {
            customPlans[i] = plan
        } else {
            customPlans.append(plan)
        }
        selectedPlanID = plan.id
    }

    func deleteCustomPlan(_ plan: FastingPlan) {
        customPlans.removeAll { $0.id == plan.id }
        if selectedPlanID == plan.id { selectedPlanID = FastingPlan.default.id }
    }

    /// For weekly plans: is the given day one of the chosen fast days?
    func isFastDay(_ date: Date = .now) -> Bool {
        guard selectedPlan.kind == .weekly else { return true }
        return weeklyFastDays.contains(Calendar.current.component(.weekday, from: date))
    }

    // MARK: Fasting

    func startFast(at start: Date = .now, targetHours: Double? = nil) {
        let plan = selectedPlan
        activeFast = ActiveFast(start: start, targetHours: targetHours ?? plan.fastingHours,
                                planID: plan.id, planName: plan.name)
        NotificationManager.shared.scheduleFastNotifications(for: activeFast!, store: self)
    }

    func updateActiveStart(_ start: Date) {
        guard var fast = activeFast else { return }
        fast.start = min(start, .now)
        activeFast = fast
        NotificationManager.shared.scheduleFastNotifications(for: fast, store: self)
    }

    func updateActiveTarget(_ hours: Double) {
        guard var fast = activeFast else { return }
        fast.targetHours = hours
        activeFast = fast
        NotificationManager.shared.scheduleFastNotifications(for: fast, store: self)
    }

    @discardableResult
    func endFast(at end: Date = .now, mood: Mood? = nil, note: String = "") -> FastRecord? {
        guard let fast = activeFast else { return nil }
        let record = FastRecord(start: fast.start, end: max(end, fast.start), targetHours: fast.targetHours,
                                planName: fast.planName, mood: mood, note: note)
        history.insert(record, at: 0)
        activeFast = nil
        NotificationManager.shared.cancelFastNotifications()
        let plan = allPlans.first { $0.id == fast.planID } ?? selectedPlan
        if notifyEatingWindow, plan.kind == .daily, plan.eatingHours > 0 {
            NotificationManager.shared.scheduleEatingWindowEnd(at: record.end.addingTimeInterval(plan.eatingHours * 3600))
        }
        return record
    }

    func cancelFast() {
        activeFast = nil
        NotificationManager.shared.cancelFastNotifications()
    }

    func update(_ record: FastRecord) {
        guard let i = history.firstIndex(where: { $0.id == record.id }) else { return }
        history[i] = record
        history.sort { $0.start > $1.start }
    }

    func delete(_ record: FastRecord) {
        history.removeAll { $0.id == record.id }
    }

    func addPastFast(_ record: FastRecord) {
        history.append(record)
        history.sort { $0.start > $1.start }
    }

    func resetAll() {
        NotificationManager.shared.cancelAll()
        activeFast = nil
        history = []
        customPlans = []
        selectedPlanID = FastingPlan.default.id
    }

    // MARK: Eating window

    /// The fast that ended most recently.
    var lastFast: FastRecord? { history.max { $0.end < $1.end } }

    /// When the eating window after the most recent fast closes (daily plans only).
    var eatingWindowEnd: Date? {
        guard activeFast == nil, selectedPlan.kind == .daily, selectedPlan.eatingHours > 0,
              let last = lastFast else { return nil }
        let end = last.end.addingTimeInterval(selectedPlan.eatingHours * 3600)
        return end > .now ? end : nil
    }

    // MARK: Stats

    var completedFasts: Int { history.filter(\.reachedGoal).count }

    var longestFast: TimeInterval { history.map(\.duration).max() ?? 0 }

    var averageFast: TimeInterval {
        history.isEmpty ? 0 : history.map(\.duration).reduce(0, +) / Double(history.count)
    }

    var totalFastingHours: Double { history.map(\.hours).reduce(0, +) }

    /// Consecutive days, ending today or yesterday, on which a goal was reached.
    var currentStreak: Int {
        let cal = Calendar.current
        let goalDays = Set(history.filter(\.reachedGoal).map { cal.startOfDay(for: $0.end) })
        var day = cal.startOfDay(for: .now)
        if !goalDays.contains(day) { day = cal.date(byAdding: .day, value: -1, to: day)! }
        var streak = 0
        while goalDays.contains(day) {
            streak += 1
            day = cal.date(byAdding: .day, value: -1, to: day)!
        }
        return streak
    }

    struct DayTotal: Identifiable {
        let day: Date
        let hours: Double
        let reachedGoal: Bool
        var id: Date { day }
    }

    /// Longest fast that ended on each of the last `days` days.
    func recentDays(_ days: Int = 7) -> [DayTotal] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: .now)
        return (0..<days).reversed().map { offset in
            let day = cal.date(byAdding: .day, value: -offset, to: today)!
            let fasts = history.filter { cal.isDate($0.end, inSameDayAs: day) }
            let best = fasts.max { $0.hours < $1.hours }
            return DayTotal(day: day, hours: best?.hours ?? 0, reachedGoal: best?.reachedGoal ?? false)
        }
    }
}
