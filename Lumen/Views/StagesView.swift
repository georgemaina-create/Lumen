import SwiftUI

/// "Body" tab: a vertical timeline of every stage, with your live position on it.
struct StagesView: View {
    @Environment(FastingStore.self) private var store
    @State private var selected: FastingStage?

    var body: some View {
        NavigationStack {
            TimelineView(.periodic(from: .now, by: 30)) { context in
                let hours = store.activeFast.map { $0.elapsed(at: context.date) / 3600 }
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(hours == nil
                             ? "What happens in your body as a fast goes on. Start a fast to see where you are."
                             : "You're \(((hours ?? 0) * 3600).short) in. Here's where you are.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .padding(.bottom, 20)

                        ForEach(FastingStage.all) { stage in
                            TimelineRow(stage: stage, hours: hours,
                                        isLast: stage.id == FastingStage.all.last?.id) {
                                selected = stage
                            }
                        }
                    }
                    .padding()
                }
                .background(GlowBackground(color: hours.map { FastingStage.stage(at: $0).color } ?? Theme.accent))
            }
            .navigationTitle("Body stages")
            .sheet(item: $selected) { StageDetailView(stage: $0) }
        }
    }
}

private struct TimelineRow: View {
    let stage: FastingStage
    let hours: Double?
    let isLast: Bool
    let onTap: () -> Void

    private var reached: Bool { (hours ?? -1) >= stage.startHour }
    private var isCurrent: Bool { hours.map { FastingStage.stage(at: $0) == stage } ?? false }

    /// How far through this stage you are (0…1), for filling the connecting line.
    private var fill: Double {
        guard let hours, let next = stage.next else { return reached ? 1 : 0 }
        return min(max((hours - stage.startHour) / (next.startHour - stage.startHour), 0), 1)
    }

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 0) {
                StageIcon(stage: stage, size: 40, active: isCurrent, dimmed: hours != nil && !reached)
                if !isLast {
                    GeometryReader { geo in
                        ZStack(alignment: .top) {
                            Capsule().fill(Color.primary.opacity(0.08))
                            Capsule()
                                .fill(LinearGradient(colors: [stage.color, stage.next?.color ?? stage.color],
                                                     startPoint: .top, endPoint: .bottom))
                                .frame(height: geo.size.height * (hours == nil ? 1 : fill))
                        }
                    }
                    .frame(width: 4)
                    .padding(.vertical, 4)
                }
            }
            .frame(width: 40)

            Button(action: onTap) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(stage.name).font(.headline)
                        if isCurrent {
                            Text("YOU ARE HERE")
                                .font(.caption2.weight(.heavy))
                                .padding(.horizontal, 8).padding(.vertical, 3)
                                .background(Capsule().fill(stage.color))
                                .foregroundStyle(.white)
                        } else if reached {
                            Image(systemName: "checkmark.circle.fill").foregroundStyle(stage.color)
                        }
                        Spacer()
                        Text(stage.startHour == 0 ? "0h" : "\(FastingPlan.fmt(stage.startHour))h+")
                            .font(.subheadline.monospacedDigit().weight(.semibold))
                            .foregroundStyle(stage.color)
                    }
                    Text(stage.headline).font(.subheadline).foregroundStyle(.secondary)
                    if isCurrent || hours == nil {
                        Text(stage.happening.first ?? "").font(.footnote)
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(isCurrent ? stage.color.opacity(0.14) : Color(.secondarySystemGroupedBackground))
                )
            }
            .buttonStyle(.plain)
            .padding(.bottom, isLast ? 0 : 14)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}
