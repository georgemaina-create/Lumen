import SwiftUI
import WidgetKit

// MARK: - Timeline

struct FastEntry: TimelineEntry {
    let date: Date
    let state: WidgetState

    var fast: ActiveFast? { state.activeFast }
    var hours: Double { fast.map { $0.elapsed(at: date) / 3600 } ?? 0 }
    var stage: FastingStage { FastingStage.stage(at: hours) }
    var reachedGoal: Bool { fast.map { $0.progress(at: date) >= 1 } ?? false }
    /// End of the eating window, if it is still open at this entry's time.
    var eatingEnd: Date? { state.eatingWindowEnd.flatMap { $0 > date ? $0 : nil } }
}

struct FastProvider: TimelineProvider {
    func placeholder(in context: Context) -> FastEntry {
        FastEntry(date: .now, state: .placeholder)
    }

    func getSnapshot(in context: Context, completion: @escaping (FastEntry) -> Void) {
        completion(FastEntry(date: .now, state: context.isPreview ? .placeholder : current))
    }

    /// One entry now, plus one at each future stage change, the goal and the end of the eating window,
    /// so the stage shown on the widget changes on time. The clocks themselves tick on their own.
    func getTimeline(in context: Context, completion: @escaping (Timeline<FastEntry>) -> Void) {
        let state = current
        let now = Date.now
        var dates: [Date] = [now]
        if let fast = state.activeFast {
            dates += FastingStage.all.map { fast.start.addingTimeInterval($0.startHour * 3600) }
            dates.append(fast.targetEnd)
        }
        if let end = state.eatingWindowEnd { dates.append(end) }
        let entries = dates.filter { $0 >= now }.sorted().map { FastEntry(date: $0, state: state) }
        completion(Timeline(entries: entries, policy: .after(now.addingTimeInterval(6 * 3600))))
    }

    private var current: WidgetState {
        WidgetState.load() ?? WidgetState(activeFast: nil, planName: FastingPlan.default.name,
                                          planRatio: FastingPlan.default.ratioLabel,
                                          planHours: FastingPlan.default.fastingHours, eatingWindowEnd: nil)
    }
}

// MARK: - Widget

struct FastWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "LumenFast", provider: FastProvider()) { entry in
            FastWidgetView(entry: entry)
                .containerBackground(for: .widget) { WidgetBackground(entry: entry) }
                .widgetURL(URL(string: "lumen://fast"))
        }
        .configurationDisplayName("Fast timer")
        .description("See your fast, your body stage and the time left.")
        .supportedFamilies([.systemSmall, .systemMedium,
                            .accessoryCircular, .accessoryRectangular, .accessoryInline])
    }
}

private struct WidgetBackground: View {
    let entry: FastEntry
    @Environment(\.widgetRenderingMode) private var mode

    var body: some View {
        if mode == .fullColor {
            ZStack {
                Color(.systemBackground)
                LinearGradient(colors: [tint.opacity(0.28), tint.opacity(0.05)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
            }
        } else {
            Color.clear
        }
    }

    private var tint: Color {
        if entry.fast != nil { return entry.stage.color }
        return entry.eatingEnd != nil ? WidgetColors.eating : WidgetColors.accent
    }
}

enum WidgetColors {
    static let accent = Color(red: 0.91, green: 0.27, blue: 0.45)
    static let eating = Color(red: 0.30, green: 0.75, blue: 0.50)
}

struct FastWidgetView: View {
    let entry: FastEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        switch family {
        case .systemMedium: MediumView(entry: entry)
        case .accessoryCircular: CircularView(entry: entry)
        case .accessoryRectangular: RectangularView(entry: entry)
        case .accessoryInline: InlineView(entry: entry)
        default: SmallView(entry: entry)
        }
    }
}

// MARK: - Home Screen

private struct SmallView: View {
    let entry: FastEntry

    var body: some View {
        if let fast = entry.fast {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    StageBadge(stage: entry.stage, size: 26)
                    Text(entry.stage.name).font(.caption.weight(.bold)).foregroundStyle(entry.stage.color)
                        .lineLimit(1).minimumScaleFactor(0.7)
                }
                Spacer(minLength: 0)
                Text(entry.reachedGoal ? "Goal reached" : "Fasting").font(.caption2).foregroundStyle(.secondary)
                Text(timerInterval: fast.start...Date.distantFuture, countsDown: false)
                    .font(.system(.title2, design: .rounded).weight(.bold))
                    .monospacedDigit()
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                ProgressView(timerInterval: fast.start...fast.targetEnd, countsDown: false) { EmptyView() } currentValueLabel: { EmptyView() }
                    .tint(entry.stage.color)
                Text("Goal \(fast.targetEnd.formatted(date: .omitted, time: .shortened))")
                    .font(.caption2).foregroundStyle(.secondary)
            }
        } else {
            IdleView(entry: entry, compact: true)
        }
    }
}

private struct MediumView: View {
    let entry: FastEntry

    var body: some View {
        if let fast = entry.fast {
            HStack(spacing: 16) {
                ZStack {
                    ProgressView(timerInterval: fast.start...fast.targetEnd, countsDown: false) { EmptyView() } currentValueLabel: { EmptyView() }
                        .progressViewStyle(.circular)
                        .tint(entry.stage.color)
                        .scaleEffect(2.6)
                    StageBadge(stage: entry.stage, size: 40)
                }
                .frame(width: 110, height: 110)

                VStack(alignment: .leading, spacing: 4) {
                    Text(fast.planName).font(.caption.weight(.semibold)).foregroundStyle(.secondary).lineLimit(1)
                    Text(timerInterval: fast.start...Date.distantFuture, countsDown: false)
                        .font(.system(.title, design: .rounded).weight(.bold))
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    Text(entry.stage.name).font(.subheadline.weight(.bold)).foregroundStyle(entry.stage.color)
                    if entry.reachedGoal {
                        Text("Goal reached · end when ready").font(.caption).foregroundStyle(.secondary)
                    } else {
                        HStack(spacing: 4) {
                            Text(fast.targetEnd, style: .timer).monospacedDigit()
                            Text("to goal")
                        }
                        .font(.caption).foregroundStyle(.secondary)
                    }
                    if let next = entry.stage.next {
                        Text("\(next.name) at \(fast.start.addingTimeInterval(next.startHour * 3600).formatted(date: .omitted, time: .shortened))")
                            .font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                    }
                }
                Spacer(minLength: 0)
            }
        } else {
            IdleView(entry: entry, compact: false)
        }
    }
}

private struct IdleView: View {
    let entry: FastEntry
    let compact: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let end = entry.eatingEnd {
                Label("Eating window", systemImage: "fork.knife")
                    .font(.caption.weight(.bold)).foregroundStyle(WidgetColors.eating)
                Spacer(minLength: 0)
                Text(end, style: .timer)
                    .font(.system(.title2, design: .rounded).weight(.bold))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text("closes \(end.formatted(date: .omitted, time: .shortened))")
                    .font(.caption2).foregroundStyle(.secondary)
            } else {
                Label("Lumen", systemImage: "timer")
                    .font(.caption.weight(.bold)).foregroundStyle(WidgetColors.accent)
                Spacer(minLength: 0)
                Text(entry.state.planRatio)
                    .font(.system(compact ? .title : .largeTitle, design: .rounded).weight(.bold))
                Text(compact ? "Tap to start" : "\(entry.state.planName) · tap to start your fast")
                    .font(.caption2).foregroundStyle(.secondary).lineLimit(2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Lock Screen

private struct CircularView: View {
    let entry: FastEntry

    var body: some View {
        if let fast = entry.fast {
            ProgressView(timerInterval: fast.start...fast.targetEnd, countsDown: false) {
                EmptyView()
            } currentValueLabel: {
                Image(systemName: entry.stage.symbol)
            }
            .progressViewStyle(.circular)
            .widgetAccentable()
        } else {
            ZStack {
                AccessoryWidgetBackground()
                VStack(spacing: 0) {
                    Image(systemName: entry.eatingEnd == nil ? "timer" : "fork.knife")
                    Text(entry.state.planRatio).font(.caption2.weight(.bold)).minimumScaleFactor(0.6)
                }
            }
        }
    }
}

private struct RectangularView: View {
    let entry: FastEntry

    var body: some View {
        if let fast = entry.fast {
            VStack(alignment: .leading, spacing: 2) {
                Label(entry.stage.name, systemImage: entry.stage.symbol)
                    .font(.headline).widgetAccentable().lineLimit(1)
                Text(timerInterval: fast.start...Date.distantFuture, countsDown: false)
                    .monospacedDigit()
                ProgressView(timerInterval: fast.start...fast.targetEnd, countsDown: false) { EmptyView() } currentValueLabel: { EmptyView() }
            }
        } else if let end = entry.eatingEnd {
            VStack(alignment: .leading, spacing: 2) {
                Label("Eating window", systemImage: "fork.knife").font(.headline).widgetAccentable()
                Text(end, style: .timer).monospacedDigit()
                Text("closes \(end.formatted(date: .omitted, time: .shortened))").font(.caption)
            }
        } else {
            VStack(alignment: .leading, spacing: 2) {
                Label("Lumen", systemImage: "timer").font(.headline).widgetAccentable()
                Text("Not fasting")
                Text(entry.state.planName).font(.caption).lineLimit(1)
            }
        }
    }
}

private struct InlineView: View {
    let entry: FastEntry

    var body: some View {
        if let fast = entry.fast {
            Label {
                Text(timerInterval: fast.start...Date.distantFuture, countsDown: false)
            } icon: {
                Image(systemName: entry.stage.symbol)
            }
        } else if let end = entry.eatingEnd {
            Label {
                Text(end, style: .timer)
            } icon: {
                Image(systemName: "fork.knife")
            }
        } else {
            Label("Not fasting · \(entry.state.planRatio)", systemImage: "timer")
        }
    }
}

// MARK: - Pieces

struct StageBadge: View {
    let stage: FastingStage
    var size: CGFloat = 32

    var body: some View {
        ZStack {
            Circle().fill(stage.color.gradient)
            Image(systemName: stage.symbol)
                .font(.system(size: size * 0.46, weight: .semibold))
                .foregroundStyle(.white)
        }
        .frame(width: size, height: size)
    }
}
