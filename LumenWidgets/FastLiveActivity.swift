import ActivityKit
import SwiftUI
import WidgetKit

/// The live timer on the Lock Screen and in the Dynamic Island while a fast is running.
struct FastLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: FastActivityAttributes.self) { context in
            LockScreenLiveView(state: context.state)
                .activityBackgroundTint(Color.black.opacity(0.55))
                .activitySystemActionForegroundColor(.white)
                .widgetURL(URL(string: "lumen://fast"))
        } dynamicIsland: { context in
            let state = context.state
            let stage = Self.stage(for: state)
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    HStack(spacing: 8) {
                        StageBadge(stage: stage, size: 36)
                        VStack(alignment: .leading, spacing: 0) {
                            Text(stage.name).font(.subheadline.weight(.bold)).foregroundStyle(stage.color)
                            Text(state.planName).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                        }
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(timerInterval: state.start...Date.distantFuture, countsDown: false)
                        .font(.system(.title3, design: .rounded).weight(.bold))
                        .monospacedDigit()
                        .multilineTextAlignment(.trailing)
                        .frame(maxWidth: 110, alignment: .trailing)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(spacing: 4) {
                        ProgressView(timerInterval: state.start...state.targetEnd, countsDown: false) { EmptyView() } currentValueLabel: { EmptyView() }
                            .tint(stage.color)
                        HStack {
                            Text("Started \(state.start.formatted(date: .omitted, time: .shortened))")
                            Spacer()
                            Text("Goal \(state.targetEnd.formatted(date: .omitted, time: .shortened))")
                        }
                        .font(.caption2).foregroundStyle(.secondary)
                    }
                }
            } compactLeading: {
                Image(systemName: stage.symbol).foregroundStyle(stage.color)
            } compactTrailing: {
                Text(timerInterval: state.start...Date.distantFuture, countsDown: false)
                    .monospacedDigit()
                    .frame(maxWidth: 64)
                    .foregroundStyle(stage.color)
            } minimal: {
                Image(systemName: stage.symbol).foregroundStyle(stage.color)
            }
            .widgetURL(URL(string: "lumen://fast"))
            .keylineTint(stage.color)
        }
    }

    /// The stage as of the last redraw. It can never be earlier than the stage the app last reported.
    static func stage(for state: FastActivityAttributes.ContentState) -> FastingStage {
        let computed = FastingStage.stage(at: max(0, Date.now.timeIntervalSince(state.start)) / 3600)
        return computed.id >= state.stageID ? computed : (FastingStage.all.first { $0.id == state.stageID } ?? computed)
    }
}

private struct LockScreenLiveView: View {
    let state: FastActivityAttributes.ContentState

    var body: some View {
        let stage = FastLiveActivity.stage(for: state)
        VStack(spacing: 10) {
            HStack(spacing: 12) {
                StageBadge(stage: stage, size: 44)
                VStack(alignment: .leading, spacing: 2) {
                    Text(stage.name).font(.headline).foregroundStyle(stage.color)
                    Text(stage.headline).font(.caption).foregroundStyle(.white.opacity(0.75)).lineLimit(1)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 0) {
                    Text(timerInterval: state.start...Date.distantFuture, countsDown: false)
                        .font(.system(.title2, design: .rounded).weight(.bold))
                        .monospacedDigit()
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.trailing)
                    Text(state.planName).font(.caption2).foregroundStyle(.white.opacity(0.7)).lineLimit(1)
                }
            }
            ProgressView(timerInterval: state.start...state.targetEnd, countsDown: false) { EmptyView() } currentValueLabel: { EmptyView() }
                .tint(stage.color)
            HStack {
                Text("Started \(state.start.formatted(date: .omitted, time: .shortened))")
                Spacer()
                Text("Goal \(state.targetEnd.formatted(date: .omitted, time: .shortened))")
            }
            .font(.caption2)
            .foregroundStyle(.white.opacity(0.7))
        }
        .padding(16)
    }
}
