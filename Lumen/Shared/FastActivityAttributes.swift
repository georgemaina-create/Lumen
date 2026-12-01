import ActivityKit
import Foundation

/// The Lock Screen and Dynamic Island live timer for a running fast.
struct FastActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var start: Date
        var targetHours: Double
        var planName: String
        /// The stage when the app last updated the timer. Changing it makes iOS redraw the view.
        var stageID: Int

        var targetEnd: Date { start.addingTimeInterval(targetHours * 3600) }
    }
}
