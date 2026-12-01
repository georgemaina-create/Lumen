import SwiftUI

/// A phase the body moves through during a fast. Hours are typical averages:
/// the real timing depends on your last meal, activity and metabolism.
struct FastingStage: Identifiable, Hashable {
    let id: Int
    let name: String
    let headline: String
    let startHour: Double
    let symbol: String
    let color: Color
    let happening: [String]
    let tips: [String]
    let evidence: String

    static func == (lhs: FastingStage, rhs: FastingStage) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

extension FastingStage {
    static let all: [FastingStage] = [
        FastingStage(
            id: 0, name: "Digesting", headline: "Your body is using your last meal",
            startHour: 0, symbol: "fork.knife", color: Color(red: 0.98, green: 0.73, blue: 0.27),
            happening: [
                "Blood sugar rises as food is absorbed.",
                "Insulin is released to move glucose into cells.",
                "Extra energy is stored as glycogen in the liver and muscles, and as fat."
            ],
            tips: ["Drink water. Black coffee and plain tea are fine during the fast."],
            evidence: "Well established physiology."
        ),
        FastingStage(
            id: 1, name: "Settling", headline: "Blood sugar is coming back down",
            startHour: 4, symbol: "drop.fill", color: Color(red: 0.98, green: 0.55, blue: 0.24),
            happening: [
                "Digestion is winding down and blood sugar returns to baseline.",
                "Insulin falls, which unlocks access to stored energy.",
                "The liver starts releasing glycogen to keep glucose steady."
            ],
            tips: ["You may feel hunger around your usual meal times. It passes in 15–20 minutes."],
            evidence: "Well established physiology."
        ),
        FastingStage(
            id: 2, name: "Glycogen burn", headline: "Running on stored sugar",
            startHour: 8, symbol: "bolt.fill", color: Color(red: 0.95, green: 0.38, blue: 0.30),
            happening: [
                "Liver glycogen is now the main fuel source.",
                "The hunger hormone ghrelin rises in waves, timed to your habits.",
                "Fat breakdown (lipolysis) begins to pick up."
            ],
            tips: ["Stay busy. A walk helps hunger pass and speeds the switch to fat."],
            evidence: "Well established physiology."
        ),
        FastingStage(
            id: 3, name: "Fat burning", headline: "The metabolic switch",
            startHour: 12, symbol: "flame.fill", color: Color(red: 0.91, green: 0.27, blue: 0.45),
            happening: [
                "Glycogen stores are running low.",
                "Your body shifts toward burning fat for fuel.",
                "The liver starts turning fatty acids into ketones."
            ],
            tips: ["Add a pinch of salt to water if you feel light-headed."],
            evidence: "Strong human evidence. Timing varies from about 12 to 16 hours."
        ),
        FastingStage(
            id: 4, name: "Ketosis", headline: "Ketones are fuelling your brain",
            startHour: 18, symbol: "brain.head.profile", color: Color(red: 0.76, green: 0.27, blue: 0.68),
            happening: [
                "Blood ketones rise to a measurable level.",
                "The brain uses ketones for part of its energy.",
                "Many people notice steadier energy and fewer cravings."
            ],
            tips: ["This is where 18:6 and 20:4 plans spend their last hours."],
            evidence: "Strong human evidence for ketone rise. Effects on focus are mostly self-reported."
        ),
        FastingStage(
            id: 5, name: "Autophagy", headline: "Cellular clean-up ramps up",
            startHour: 24, symbol: "arrow.3.trianglepath", color: Color(red: 0.55, green: 0.33, blue: 0.85),
            happening: [
                "Liver glycogen is largely used up.",
                "Cells increase autophagy, recycling worn-out parts.",
                "Insulin is very low and fat burning is high."
            ],
            tips: ["Electrolytes matter now: sodium, potassium and magnesium."],
            evidence: "Autophagy timing in humans is not well measured. Most data comes from animal studies."
        ),
        FastingStage(
            id: 6, name: "Deep ketosis", headline: "Fat is now your main fuel",
            startHour: 36, symbol: "sparkles", color: Color(red: 0.36, green: 0.40, blue: 0.90),
            happening: [
                "Ketone levels are high and still climbing.",
                "Insulin sensitivity is improving.",
                "Inflammation markers may begin to fall."
            ],
            tips: ["Rest more. Avoid hard workouts and stand up slowly."],
            evidence: "Ketone and insulin changes are well documented. Inflammation effects are mixed."
        ),
        FastingStage(
            id: 7, name: "Growth hormone", headline: "Protecting muscle",
            startHour: 48, symbol: "figure.strengthtraining.traditional", color: Color(red: 0.24, green: 0.55, blue: 0.92),
            happening: [
                "Growth hormone is several times higher than normal.",
                "This helps preserve lean muscle while fat is burned.",
                "Hunger often fades compared with day one."
            ],
            tips: ["Plan your refeed: start small with soup, eggs or vegetables."],
            evidence: "Human studies show large growth hormone increases during multi-day fasts."
        ),
        FastingStage(
            id: 8, name: "Renewal", headline: "Immune system refresh",
            startHour: 72, symbol: "shield.lefthalf.filled", color: Color(red: 0.20, green: 0.70, blue: 0.75),
            happening: [
                "Old immune cells may be broken down and replaced after refeeding.",
                "Ketosis is at its deepest.",
                "The body is in full conservation mode."
            ],
            tips: ["End the fast if you feel faint, confused or unwell. Refeed slowly."],
            evidence: "Early research, mostly in animals. Do not fast this long without medical advice."
        ),
    ]

    static func stage(at hours: Double) -> FastingStage {
        all.last { hours >= $0.startHour } ?? all[0]
    }

    var next: FastingStage? {
        FastingStage.all.first { $0.id == id + 1 }
    }
}
