import SwiftUI

/// Summary + journal shown when ending a fast.
struct EndFastSheet: View {
    @Environment(FastingStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var endTime = Date.now
    @State private var mood: Mood?
    @State private var note = ""
    @State private var celebrate = false

    var body: some View {
        NavigationStack {
            if let fast = store.activeFast {
                let duration = max(0, endTime.timeIntervalSince(fast.start))
                let stage = FastingStage.stage(at: duration / 3600)
                let reached = duration / 3600 >= fast.targetHours - 0.01

                Form {
                    Section {
                        VStack(spacing: 12) {
                            StageIcon(stage: stage, size: 72, active: true)
                                .scaleEffect(celebrate ? 1 : 0.6)
                                .animation(.spring(duration: 0.6, bounce: 0.5), value: celebrate)
                            Text(duration.short).font(.system(size: 40, weight: .bold, design: .rounded))
                            Text(reached ? "Goal reached. Great work!" : "You fasted \(Int(duration / 3600 / fast.targetHours * 100))% of your \(FastingPlan.fmt(fast.targetHours))h goal.")
                                .font(.subheadline).foregroundStyle(.secondary)
                            Text("Deepest stage: \(stage.name)").font(.subheadline.weight(.semibold)).foregroundStyle(stage.color)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                    }

                    Section("Ended") {
                        DatePicker("End time", selection: $endTime, in: fast.start...Date.now)
                    }

                    Section("How did it feel?") {
                        MoodPicker(mood: $mood)
                        TextField("Notes (hunger, energy, what you ate after…)", text: $note, axis: .vertical)
                            .lineLimit(2...5)
                    }

                    if fast.targetHours > 24 {
                        Section("Breaking a long fast") {
                            Text("Start with something small and gentle such as broth, eggs, yogurt or cooked vegetables. Wait an hour before a full meal.")
                                .font(.footnote)
                        }
                    }
                }
                .navigationTitle("End fast")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Keep going") { dismiss() } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            store.endFast(at: endTime, mood: mood, note: note)
                            dismiss()
                        }
                        .bold()
                    }
                }
                .onAppear { celebrate = true }
                .sensoryFeedback(.success, trigger: celebrate)
            }
        }
        .presentationDetents([.large])
    }
}

struct MoodPicker: View {
    @Binding var mood: Mood?

    var body: some View {
        HStack {
            ForEach(Mood.allCases) { m in
                Button {
                    mood = (mood == m) ? nil : m
                } label: {
                    VStack(spacing: 4) {
                        Text(m.emoji).font(.title)
                        Text(m.label).font(.caption2)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                    .background(RoundedRectangle(cornerRadius: 12).fill(mood == m ? Theme.accent.opacity(0.18) : .clear))
                }
                .buttonStyle(.plain)
            }
        }
    }
}

/// Pick a date/time in the past (start time of a fast).
struct TimePickerSheet: View {
    let title: String
    let initial: Date
    let onSave: (Date) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var date: Date

    init(title: String, initial: Date, onSave: @escaping (Date) -> Void) {
        self.title = title
        self.initial = initial
        self.onSave = onSave
        _date = State(initialValue: initial)
    }

    var body: some View {
        NavigationStack {
            Form {
                DatePicker("Start", selection: $date, in: Date.now.addingTimeInterval(-7 * 86400)...Date.now)
                    .datePickerStyle(.graphical)
                Text("Fasting for \(Date.now.timeIntervalSince(date).short)")
                    .foregroundStyle(.secondary)
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { onSave(date); dismiss() }.bold()
                }
            }
        }
        .presentationDetents([.large])
    }
}

/// Change the goal of the running fast.
struct GoalEditorSheet: View {
    @State var hours: Double
    let onSave: (Double) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Stepper(value: $hours, in: 1...168, step: 1) {
                        HStack {
                            Text("Goal")
                            Spacer()
                            Text("\(FastingPlan.fmt(hours)) hours").bold().monospacedDigit()
                        }
                    }
                }
                Section("Quick picks") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach([12.0, 14, 16, 18, 20, 23, 24, 36, 48, 72], id: \.self) { h in
                                Button("\(FastingPlan.fmt(h))h") { hours = h }
                                    .buttonStyle(.bordered)
                                    .tint(hours == h ? Theme.accent : .secondary)
                            }
                        }
                    }
                }
                Section {
                    let stage = FastingStage.stage(at: hours)
                    Label("At \(FastingPlan.fmt(hours))h you'll reach \(stage.name).", systemImage: stage.symbol)
                        .foregroundStyle(stage.color)
                }
            }
            .navigationTitle("Change goal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { onSave(hours); dismiss() }.bold()
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

/// Full explanation of one stage.
struct StageDetailView: View {
    let stage: FastingStage
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    VStack(spacing: 12) {
                        StageIcon(stage: stage, size: 96, active: true)
                        Text(stage.name).font(.largeTitle.bold())
                        Text(stage.startHour == 0 ? "From your last bite" : "From about \(FastingPlan.fmt(stage.startHour)) hours")
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 12).padding(.vertical, 4)
                            .background(Capsule().fill(stage.color.opacity(0.15)))
                            .foregroundStyle(stage.color)
                        Text(stage.headline).font(.title3).multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)

                    section("What's happening in your body", icon: "waveform.path.ecg", items: stage.happening)
                    section("Tips", icon: "lightbulb", items: stage.tips)

                    Card {
                        Label {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("How sure is the science?").font(.subheadline.weight(.semibold))
                                Text(stage.evidence).font(.footnote).foregroundStyle(.secondary)
                            }
                        } icon: {
                            Image(systemName: "checkmark.seal").foregroundStyle(stage.color)
                        }
                    }

                    Text("Timings are typical averages. Yours depend on your last meal, activity and metabolism. Lumen is not medical advice.")
                        .font(.caption).foregroundStyle(.secondary)
                }
                .padding()
            }
            .background(GlowBackground(color: stage.color))
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
    }

    private func section(_ title: String, icon: String, items: [String]) -> some View {
        Card(tint: stage.color) {
            VStack(alignment: .leading, spacing: 10) {
                Label(title, systemImage: icon).font(.headline).foregroundStyle(stage.color)
                ForEach(items, id: \.self) { item in
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Circle().fill(stage.color).frame(width: 6, height: 6)
                        Text(item)
                    }
                }
            }
        }
    }
}

/// Paste a backup copied from the Lumen web version.
struct ImportBackupSheet: View {
    @Environment(FastingStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    @State private var error: String?
    @State private var done: String?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Paste your backup here", text: $text, axis: .vertical)
                        .lineLimit(6...12)
                        .font(.footnote.monospaced())
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                    if UIPasteboard.general.hasStrings {
                        Button("Paste", systemImage: "doc.on.clipboard") {
                            text = UIPasteboard.general.string ?? ""
                        }
                    }
                } footer: {
                    Text("In Lumen web, open Progress and tap Copy backup. Your fasts and custom plans are added. Nothing here is deleted.")
                }
                if let error {
                    Section { Label(error, systemImage: "exclamationmark.triangle").foregroundStyle(.orange) }
                }
                if let done {
                    Section { Label(done, systemImage: "checkmark.circle.fill").foregroundStyle(Theme.eating) }
                }
            }
            .navigationTitle("Import from web")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(done == nil ? "Cancel" : "Done") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Import") { runImport() }
                        .bold()
                        .disabled(text.isEmpty || done != nil)
                }
            }
        }
    }

    private func runImport() {
        do {
            let r = try store.importWebBackup(text)
            error = nil
            var parts = ["\(r.fasts) fast\(r.fasts == 1 ? "" : "s")"]
            if r.plans > 0 { parts.append("\(r.plans) custom plan\(r.plans == 1 ? "" : "s")") }
            done = "Imported " + parts.joined(separator: " and ") + (r.startedFast ? ", and your running fast." : ".")
        } catch let e {
            error = e.localizedDescription
        }
    }
}
