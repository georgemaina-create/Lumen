import Foundation

enum Mood: String, Codable, CaseIterable, Identifiable {
    case great, good, okay, tough, awful
    var id: String { rawValue }
    var emoji: String {
        switch self {
        case .great: return "😄"
        case .good: return "🙂"
        case .okay: return "😐"
        case .tough: return "😣"
        case .awful: return "😫"
        }
    }
    var label: String { rawValue.capitalized }
}

/// The fast that is currently running.
struct ActiveFast: Codable, Equatable {
    var start: Date
    var targetHours: Double
    var planID: String
    var planName: String

    var targetEnd: Date { start.addingTimeInterval(targetHours * 3600) }

    func elapsed(at now: Date) -> TimeInterval { max(0, now.timeIntervalSince(start)) }
    func progress(at now: Date) -> Double { elapsed(at: now) / (targetHours * 3600) }
}

/// A completed (or ended early) fast.
struct FastRecord: Identifiable, Codable, Hashable {
    var id = UUID()
    var start: Date
    var end: Date
    var targetHours: Double
    var planName: String
    var mood: Mood?
    var note: String = ""

    var duration: TimeInterval { max(0, end.timeIntervalSince(start)) }
    var hours: Double { duration / 3600 }
    var reachedGoal: Bool { hours >= targetHours - 0.01 }
    var deepestStage: FastingStage { FastingStage.stage(at: hours) }
}

extension TimeInterval {
    /// 5:07:42 style.
    var clock: String {
        let total = Int(self)
        let h = total / 3600, m = (total % 3600) / 60, s = total % 60
        return String(format: "%d:%02d:%02d", h, m, s)
    }

    /// "16h 5m" style.
    var short: String {
        let total = Int(self) / 60
        let h = total / 60, m = total % 60
        if h == 0 { return "\(m)m" }
        return m == 0 ? "\(h)h" : "\(h)h \(m)m"
    }
}
