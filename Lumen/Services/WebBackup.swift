import Foundation

/// The backup text that the Lumen web version copies from its Progress tab.
/// Times there are milliseconds since 1970 and weekdays run 0 = Sunday … 6 = Saturday.
struct WebBackup: Decodable {
    struct Fast: Decodable {
        var start: Double
        var targetHours: Double
        var planId: String?
        var planName: String?
    }

    struct Record: Decodable {
        var start: Double
        var end: Double
        var targetHours: Double
        var planName: String?
        var mood: String?
        var note: String?
    }

    struct Plan: Decodable {
        var id: String
        var name: String
        var fast: Double
        var eat: Double?
        var kind: String
        var diff: Int?
        var summary: String?
        var days: Int?
        var kcal: Int?
    }

    var activeFast: Fast?
    var history: [Record]
    var selectedPlanId: String?
    var customPlans: [Plan]?
    var weeklyFastDays: [Int]?

    enum ImportError: LocalizedError {
        case notABackup
        var errorDescription: String? {
            "That doesn't look like a Lumen backup. Copy the whole text from the web version and try again."
        }
    }

    static func parse(_ text: String) throws -> WebBackup {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let data = trimmed.data(using: .utf8),
              let backup = try? JSONDecoder().decode(WebBackup.self, from: data) else {
            throw ImportError.notABackup
        }
        return backup
    }

    /// Plan IDs that differ between the web and iOS versions.
    static func planID(_ webID: String) -> String {
        webID == "24w" ? "eat-stop-eat" : webID
    }

    static func date(_ ms: Double) -> Date { Date(timeIntervalSince1970: ms / 1000) }
}

extension FastingStore {
    struct ImportResult {
        var fasts = 0
        var plans = 0
        var startedFast = false
    }

    /// Adds fasts and custom plans from a web backup. Nothing already in the app is removed,
    /// and fasts that are already here (same start time) are skipped.
    @discardableResult
    func importWebBackup(_ text: String) throws -> ImportResult {
        let backup = try WebBackup.parse(text)
        var result = ImportResult()

        let customs = (backup.customPlans ?? []).map { p -> FastingPlan in
            let kind = PlanKind(rawValue: p.kind) ?? .daily
            return FastingPlan(id: p.id, name: p.name, fastingHours: p.fast, eatingHours: p.eat ?? 0, kind: kind,
                               difficulty: Difficulty(rawValue: p.diff ?? 2) ?? .intermediate,
                               summary: p.summary ?? "", fastDaysPerWeek: p.days, fastDayCalories: p.kcal,
                               isCustom: true)
        }
        let newPlans = customs.filter { plan in !allPlans.contains { $0.id == plan.id } }
        if !newPlans.isEmpty {
            customPlans += newPlans
            result.plans = newPlans.count
        }

        let existingStarts = history.map { $0.start.timeIntervalSince1970 }
        let records = backup.history.compactMap { r -> FastRecord? in
            let start = WebBackup.date(r.start)
            guard r.end >= r.start,
                  !existingStarts.contains(where: { abs($0 - start.timeIntervalSince1970) < 60 }) else { return nil }
            return FastRecord(start: start, end: WebBackup.date(r.end), targetHours: r.targetHours,
                              planName: r.planName ?? "Fast", mood: r.mood.flatMap(Mood.init(rawValue:)),
                              note: r.note ?? "")
        }
        if !records.isEmpty {
            history = (history + records).sorted { $0.start > $1.start }
            result.fasts = records.count
        }

        if let days = backup.weeklyFastDays, !days.isEmpty {
            weeklyFastDays = Set(days.filter { (0...6).contains($0) }.map { $0 + 1 })
        }
        if let id = backup.selectedPlanId.map(WebBackup.planID), allPlans.contains(where: { $0.id == id }) {
            selectedPlanID = id
        }

        if activeFast == nil, let f = backup.activeFast {
            let plan = allPlans.first { $0.id == WebBackup.planID(f.planId ?? "") }
            let fast = ActiveFast(start: min(WebBackup.date(f.start), .now), targetHours: f.targetHours,
                                  planID: plan?.id ?? selectedPlanID, planName: f.planName ?? plan?.name ?? selectedPlan.name)
            activeFast = fast
            NotificationManager.shared.scheduleFastNotifications(for: fast, store: self)
            result.startedFast = true
        }
        return result
    }
}
