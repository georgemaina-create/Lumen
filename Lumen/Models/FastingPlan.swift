import Foundation

/// How a plan is scheduled.
enum PlanKind: String, Codable, CaseIterable {
    /// Fast every day with a fixed fasting / eating split (16:8, 18:6 …).
    case daily
    /// Fast on selected weekdays only (5:2, 4:3). On a fast day the timer runs a 24h target.
    case weekly
    /// One-off long fasts (36h, 48h, 72h).
    case extended

    var title: String {
        switch self {
        case .daily: return "Daily time-restricted eating"
        case .weekly: return "Weekly plans"
        case .extended: return "Extended fasts"
        }
    }
}

enum Difficulty: Int, Codable, CaseIterable, Comparable {
    case beginner = 1, intermediate, advanced, expert

    static func < (lhs: Difficulty, rhs: Difficulty) -> Bool { lhs.rawValue < rhs.rawValue }

    var label: String {
        switch self {
        case .beginner: return "Beginner"
        case .intermediate: return "Intermediate"
        case .advanced: return "Advanced"
        case .expert: return "Expert"
        }
    }
}

struct FastingPlan: Identifiable, Codable, Hashable {
    var id: String
    var name: String
    var fastingHours: Double
    var eatingHours: Double
    var kind: PlanKind
    var difficulty: Difficulty
    var summary: String
    /// For weekly plans: how many fast days per week the plan recommends.
    var fastDaysPerWeek: Int?
    /// For weekly plans: suggested calorie cap on fast days (nil = water fast).
    var fastDayCalories: Int?
    var isCustom: Bool = false

    var ratioLabel: String {
        switch kind {
        case .daily:
            return "\(Self.fmt(fastingHours)):\(Self.fmt(eatingHours))"
        case .weekly:
            let days = fastDaysPerWeek ?? 2
            return "\(7 - days):\(days)"
        case .extended:
            return "\(Self.fmt(fastingHours))h"
        }
    }

    var needsMedicalCaution: Bool { fastingHours > 24 }

    static func fmt(_ h: Double) -> String {
        h.truncatingRemainder(dividingBy: 1) == 0 ? String(Int(h)) : String(format: "%.1f", h)
    }
}

extension FastingPlan {
    static let presets: [FastingPlan] = [
        FastingPlan(id: "12-12", name: "Gentle start", fastingHours: 12, eatingHours: 12, kind: .daily,
                    difficulty: .beginner,
                    summary: "Mostly the overnight fast you already do. A good first week."),
        FastingPlan(id: "14-10", name: "Steady", fastingHours: 14, eatingHours: 10, kind: .daily,
                    difficulty: .beginner,
                    summary: "Push breakfast back a little. Easy to keep up long term."),
        FastingPlan(id: "16-8", name: "Classic 16:8", fastingHours: 16, eatingHours: 8, kind: .daily,
                    difficulty: .intermediate,
                    summary: "The most popular plan. Skip breakfast or dinner and eat within 8 hours."),
        FastingPlan(id: "18-6", name: "Focused 18:6", fastingHours: 18, eatingHours: 6, kind: .daily,
                    difficulty: .intermediate,
                    summary: "More time in fat-burning. Usually two meals in a 6 hour window."),
        FastingPlan(id: "20-4", name: "Warrior 20:4", fastingHours: 20, eatingHours: 4, kind: .daily,
                    difficulty: .advanced,
                    summary: "One main meal plus a small one inside a 4 hour window."),
        FastingPlan(id: "omad", name: "One meal a day", fastingHours: 23, eatingHours: 1, kind: .daily,
                    difficulty: .advanced,
                    summary: "OMAD. A single nutrient-dense meal each day."),
        FastingPlan(id: "5-2", name: "5:2", fastingHours: 24, eatingHours: 0, kind: .weekly,
                    difficulty: .intermediate,
                    summary: "Eat normally 5 days. On 2 non-consecutive days keep to about 500–600 kcal.",
                    fastDaysPerWeek: 2, fastDayCalories: 500),
        FastingPlan(id: "4-3", name: "Alternate day 4:3", fastingHours: 24, eatingHours: 0, kind: .weekly,
                    difficulty: .advanced,
                    summary: "Three low-calorie or fasting days a week, spread out.",
                    fastDaysPerWeek: 3, fastDayCalories: 500),
        FastingPlan(id: "eat-stop-eat", name: "24h weekly", fastingHours: 24, eatingHours: 0, kind: .weekly,
                    difficulty: .advanced,
                    summary: "One full 24 hour fast once or twice a week, dinner to dinner.",
                    fastDaysPerWeek: 1, fastDayCalories: nil),
        FastingPlan(id: "36h", name: "36 hour fast", fastingHours: 36, eatingHours: 0, kind: .extended,
                    difficulty: .expert,
                    summary: "Skip a full day of eating: dinner one day to breakfast two days later."),
        FastingPlan(id: "48h", name: "48 hour fast", fastingHours: 48, eatingHours: 0, kind: .extended,
                    difficulty: .expert,
                    summary: "Two days of fasting. Plan electrolytes and a gentle refeed."),
        FastingPlan(id: "72h", name: "72 hour fast", fastingHours: 72, eatingHours: 0, kind: .extended,
                    difficulty: .expert,
                    summary: "Three days. Only with experience and ideally medical supervision."),
    ]

    static let `default` = presets.first { $0.id == "16-8" }!
}
