import ActivityKit
import Foundation

/// Starts, updates and ends the live timer on the Lock Screen and in the Dynamic Island.
enum LiveActivityManager {
    /// Make the live timer match the running fast (or remove it when there is none).
    static func sync(with fast: ActiveFast?, enabled: Bool) {
        let running = Activity<FastActivityAttributes>.activities
        guard enabled, let fast, ActivityAuthorizationInfo().areActivitiesEnabled else {
            for activity in running { end(activity) }
            return
        }

        let state = FastActivityAttributes.ContentState(start: fast.start, targetHours: fast.targetHours,
                                                         planName: fast.planName,
                                                         stageID: FastingStage.stage(at: fast.elapsed(at: .now) / 3600).id)
        // Marked stale shortly after the goal so the Lock Screen can show it as finished.
        let content = ActivityContent(state: state, staleDate: fast.targetEnd.addingTimeInterval(12 * 3600))

        if let first = running.first {
            if first.content.state != state {
                Task { await first.update(content) }
            }
            for extra in running.dropFirst() { end(extra) }
        } else {
            _ = try? Activity.request(attributes: FastActivityAttributes(), content: content, pushType: nil)
        }
    }

    private static func end(_ activity: Activity<FastActivityAttributes>) {
        Task { await activity.end(nil, dismissalPolicy: .immediate) }
    }
}
