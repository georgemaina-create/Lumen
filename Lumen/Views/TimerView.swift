import SwiftUI

struct TimerView: View {
    @Environment(FastingStore.self) private var store
    @State private var showEnd = false
    @State private var showEditStart = false
    @State private var showStartEarlier = false
    @State private var showGoalEditor = false
    @State private var confirmCancel = false
    @State private var selectedStage: FastingStage?
    @AppStorage("showRemaining") private var showRemaining = false

    var body: some View {
        NavigationStack {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                let now = context.date
                ScrollView {
                    VStack(spacing: 22) {
                        if let fast = store.activeFast {
                            activeContent(fast, now: now)
                        } else {
                            idleContent(now: now)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 32)
                }
                .background(GlowBackground(color: glowColor(now: now)))
            }
            .navigationTitle(store.activeFast == nil ? "Lumen" : "Fasting")
            .toolbar {
                if store.activeFast != nil {
                    ToolbarItem(placement: .topBarTrailing) {
                        Menu {
                            Button("Edit start time", systemImage: "clock.arrow.circlepath") { showEditStart = true }
                            Button("Change goal", systemImage: "target") { showGoalEditor = true }
                            Button("Cancel fast", systemImage: "xmark.circle", role: .destructive) { confirmCancel = true }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                        }
                    }
                }
            }
            .sheet(isPresented: $showEnd) { EndFastSheet() }
            .sheet(item: $selectedStage) { StageDetailView(stage: $0) }
            .sheet(isPresented: $showEditStart) {
                TimePickerSheet(title: "When did you start?", initial: store.activeFast?.start ?? .now) {
                    store.updateActiveStart($0)
                }
            }
            .sheet(isPresented: $showStartEarlier) {
                TimePickerSheet(title: "When did you stop eating?", initial: .now.addingTimeInterval(-3600)) {
                    store.startFast(at: $0)
                }
            }
            .sheet(isPresented: $showGoalEditor) {
                GoalEditorSheet(hours: store.activeFast?.targetHours ?? 16) { store.updateActiveTarget($0) }
            }
            .confirmationDialog("Cancel this fast?", isPresented: $confirmCancel, titleVisibility: .visible) {
                Button("Cancel fast without saving", role: .destructive) { store.cancelFast() }
            } message: {
                Text("It won't be added to your history. To save it, use End fast instead.")
            }
        }
    }

    private func glowColor(now: Date) -> Color {
        guard let fast = store.activeFast else {
            return store.eatingWindowEnd != nil ? Theme.eating : Theme.accent
        }
        return FastingStage.stage(at: fast.elapsed(at: now) / 3600).color
    }

    // MARK: Active fast

    @ViewBuilder
    private func activeContent(_ fast: ActiveFast, now: Date) -> some View {
        let elapsed = fast.elapsed(at: now)
        let hours = elapsed / 3600
        let stage = FastingStage.stage(at: hours)
        let progress = fast.progress(at: now)

        Label(fast.planName, systemImage: "flame")
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, 14).padding(.vertical, 6)
            .background(Capsule().fill(stage.color.opacity(0.15)))
            .foregroundStyle(stage.color)
            .padding(.top, 8)

        ProgressRing(progress: progress, targetHours: fast.targetHours) {
            VStack(spacing: 6) {
                Text(showRemaining ? (progress >= 1 ? "Past goal" : "Remaining") : (progress >= 1 ? "Goal reached" : "Elapsed"))
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(progress >= 1 ? AnyShapeStyle(stage.color) : AnyShapeStyle(.secondary))
                Text(showRemaining
                     ? (progress >= 1 ? "+" + now.timeIntervalSince(fast.targetEnd).clock : fast.targetEnd.timeIntervalSince(now).clock)
                     : elapsed.clock)
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                Text(showRemaining
                     ? "\(elapsed.short) fasted"
                     : (progress >= 1
                        ? "+\(now.timeIntervalSince(fast.targetEnd).short) extra"
                        : "\(fast.targetEnd.timeIntervalSince(now).short) to go"))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text("\(Int(min(progress, 9.99) * 100))%")
                    .font(.caption.weight(.bold))
                    .padding(.horizontal, 10).padding(.vertical, 3)
                    .background(Capsule().fill(stage.color.opacity(0.15)))
                    .foregroundStyle(stage.color)
            }
        }
        .padding(.horizontal, 12)
        .onTapGesture { selectedStage = stage }

        Picker("Timer display", selection: $showRemaining) {
            Text("Elapsed").tag(false)
            Text("Remaining").tag(true)
        }
        .pickerStyle(.segmented)
        .frame(maxWidth: 280)

        HStack {
            TimeTile(title: "Started", value: fast.start.dayTimeLabel, systemImage: "play.fill") {
                showEditStart = true
            }
            TimeTile(title: "Goal \(FastingPlan.fmt(fast.targetHours))h", value: fast.targetEnd.dayTimeLabel,
                     systemImage: "flag.checkered") {
                showGoalEditor = true
            }
        }

        Button(progress >= 1 ? "End fast 🎉" : "End fast") { showEnd = true }
            .buttonStyle(PrimaryButtonStyle(color: stage.color))

        CurrentStageCard(stage: stage, hours: hours) { selectedStage = stage }

        StageStrip(hours: hours, targetHours: fast.targetHours) { selectedStage = $0 }

        if fast.targetHours > 24 {
            SafetyNote()
        }
    }

    // MARK: Not fasting

    @ViewBuilder
    private func idleContent(now: Date) -> some View {
        let plan = store.selectedPlan

        if let windowEnd = store.eatingWindowEnd, let last = store.history.first {
            let total = windowEnd.timeIntervalSince(last.end)
            let progress = now.timeIntervalSince(last.end) / max(total, 1)
            ProgressRing(progress: progress, targetHours: total / 3600,
                         gradient: Gradient(colors: [Theme.eating.opacity(0.6), Theme.eating]),
                         showStageMarkers: false) {
                VStack(spacing: 6) {
                    Text("Eating window").font(.footnote.weight(.semibold)).foregroundStyle(Theme.eating)
                    Text(windowEnd.timeIntervalSince(now).clock)
                        .font(.system(size: 44, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .contentTransition(.numericText())
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)
                    Text("closes \(windowEnd.timeLabel)").font(.subheadline).foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 12)
            .padding(.top, 8)
        } else {
            ProgressRing(progress: 0, targetHours: plan.fastingHours) {
                VStack(spacing: 6) {
                    Text("Ready").font(.footnote.weight(.semibold)).foregroundStyle(.secondary)
                    Text(plan.ratioLabel)
                        .font(.system(size: 52, weight: .bold, design: .rounded))
                    Text(plan.name).font(.subheadline).foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 12)
            .padding(.top, 8)
        }

        if plan.kind == .weekly && !store.isFastDay(now) {
            Card(tint: Theme.eating) {
                Label("Today is a normal eating day on your \(plan.name) plan. You can still start a fast.",
                      systemImage: "leaf")
                    .font(.subheadline)
            }
        }

        Button("Start \(FastingPlan.fmt(plan.fastingHours))h fast") {
            NotificationManager.shared.requestPermission()
            store.startFast()
        }
        .buttonStyle(PrimaryButtonStyle())

        Button("I started earlier") { showStartEarlier = true }
            .font(.subheadline.weight(.semibold))

        Card {
            VStack(alignment: .leading, spacing: 10) {
                Text("Your fast, stage by stage").font(.headline)
                Text("Here's what to expect on a \(FastingPlan.fmt(plan.fastingHours)) hour fast.")
                    .font(.subheadline).foregroundStyle(.secondary)
                ForEach(FastingStage.all.filter { $0.startHour < plan.fastingHours }) { stage in
                    Button { selectedStage = stage } label: {
                        HStack(spacing: 12) {
                            StageIcon(stage: stage, size: 34)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(stage.name).font(.subheadline.weight(.semibold))
                                Text(stage.headline).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text("\(FastingPlan.fmt(stage.startHour))h").font(.caption.monospacedDigit()).foregroundStyle(.secondary)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }

        if let last = store.history.first {
            Card {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Last fast").font(.caption).foregroundStyle(.secondary)
                        Text(last.duration.short).font(.title3.bold())
                        Text("Reached \(last.deepestStage.name)").font(.caption).foregroundStyle(last.deepestStage.color)
                    }
                    Spacer()
                    StageIcon(stage: last.deepestStage, size: 44)
                }
            }
        }
    }
}

// MARK: - Pieces

private struct TimeTile: View {
    let title: String
    let value: String
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 4) {
                Label(title, systemImage: systemImage).font(.caption).foregroundStyle(.secondary)
                HStack {
                    Text(value).font(.subheadline.weight(.semibold)).foregroundStyle(.primary)
                    Spacer()
                    Image(systemName: "pencil").font(.caption).foregroundStyle(.tertiary)
                }
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Color(.secondarySystemGroupedBackground)))
        }
        .buttonStyle(.plain)
    }
}

struct CurrentStageCard: View {
    let stage: FastingStage
    let hours: Double
    let onTap: () -> Void

    var body: some View {
        Card(tint: stage.color) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 14) {
                    StageIcon(stage: stage, size: 52, active: true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("RIGHT NOW").font(.caption2.weight(.bold)).foregroundStyle(stage.color)
                        Text(stage.name).font(.title3.bold())
                        Text(stage.headline).font(.subheadline).foregroundStyle(.secondary)
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    ForEach(stage.happening, id: \.self) { line in
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Circle().fill(stage.color).frame(width: 6, height: 6)
                            Text(line).font(.subheadline)
                        }
                    }
                }

                if let next = stage.next {
                    let span = next.startHour - stage.startHour
                    let p = min(max((hours - stage.startHour) / span, 0), 1)
                    VStack(alignment: .leading, spacing: 6) {
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(Color.primary.opacity(0.08))
                                Capsule()
                                    .fill(LinearGradient(colors: [stage.color, next.color], startPoint: .leading, endPoint: .trailing))
                                    .frame(width: max(8, geo.size.width * p))
                            }
                        }
                        .frame(height: 8)
                        HStack {
                            Text("Next: \(next.name)").font(.caption.weight(.semibold))
                            Spacer()
                            Text("in \(((next.startHour - hours) * 3600).short)").font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }

                Button("Learn more", systemImage: "info.circle", action: onTap)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(stage.color)
            }
        }
    }
}

struct StageStrip: View {
    let hours: Double
    let targetHours: Double
    let onSelect: (FastingStage) -> Void

    var body: some View {
        let current = FastingStage.stage(at: hours)
        VStack(alignment: .leading, spacing: 10) {
            Text("Stages").font(.headline).padding(.leading, 4)
            ScrollViewReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 14) {
                        ForEach(FastingStage.all) { stage in
                            let reached = hours >= stage.startHour
                            Button { onSelect(stage) } label: {
                                VStack(spacing: 6) {
                                    StageIcon(stage: stage, size: 46, active: stage == current, dimmed: !reached)
                                    Text(stage.name).font(.caption2.weight(.semibold)).lineLimit(1)
                                    Text("\(FastingPlan.fmt(stage.startHour))h")
                                        .font(.caption2.monospacedDigit())
                                        .foregroundStyle(stage.startHour > targetHours ? .tertiary : .secondary)
                                }
                                .frame(width: 74)
                                .opacity(stage.startHour > targetHours && !reached ? 0.6 : 1)
                            }
                            .buttonStyle(.plain)
                            .id(stage.id)
                        }
                    }
                    .padding(.vertical, 8)
                    .padding(.horizontal, 6)
                }
                .onAppear { proxy.scrollTo(current.id, anchor: .center) }
                .onChange(of: current.id) { _, id in
                    withAnimation { proxy.scrollTo(id, anchor: .center) }
                }
            }
        }
    }
}

struct SafetyNote: View {
    var body: some View {
        Card(tint: .orange) {
            Label {
                Text("Long fasts aren't for everyone. Drink water, keep up electrolytes, and stop if you feel faint, confused or unwell. Talk to a doctor first if you take medication, are pregnant, or have diabetes or a history of eating disorders.")
                    .font(.footnote)
            } icon: {
                Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
            }
        }
    }
}
