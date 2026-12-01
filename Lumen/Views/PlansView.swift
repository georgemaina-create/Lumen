import SwiftUI

struct PlansView: View {
    @Environment(FastingStore.self) private var store
    @State private var editing: FastingPlan?
    @State private var creating = false

    var body: some View {
        NavigationStack {
            List {
                if store.activeFast != nil {
                    Section {
                        Label("A new plan applies from your next fast. To change the current one, use Change goal on the Fast tab.",
                              systemImage: "info.circle")
                            .font(.footnote)
                    }
                }

                ForEach(PlanKind.allCases, id: \.self) { kind in
                    Section {
                        ForEach(FastingPlan.presets.filter { $0.kind == kind }) { plan in
                            PlanRow(plan: plan, selected: plan.id == store.selectedPlanID) {
                                store.selectedPlanID = plan.id
                            }
                        }
                    } header: {
                        Text(kind.title)
                    } footer: {
                        if kind == .extended {
                            Text("Fasts over 24 hours should only be done with experience and, ideally, medical advice.")
                        } else if kind == .weekly {
                            Text("Pick your fast days in Settings. On those days Lumen runs a 24 hour timer.")
                        }
                    }
                }

                Section {
                    ForEach(store.customPlans) { plan in
                        PlanRow(plan: plan, selected: plan.id == store.selectedPlanID) {
                            store.selectedPlanID = plan.id
                        }
                        .swipeActions {
                            Button("Delete", role: .destructive) { store.deleteCustomPlan(plan) }
                            Button("Edit") { editing = plan }.tint(.blue)
                        }
                    }
                    Button {
                        creating = true
                    } label: {
                        Label("Create custom plan", systemImage: "plus.circle.fill")
                    }
                } header: {
                    Text("Your plans")
                } footer: {
                    Text("Set any fasting length, from a 13 hour overnight fast to multi-day fasts, or your own weekly pattern.")
                }
            }
            .navigationTitle("Plans")
            .toolbar {
                Button("New plan", systemImage: "plus") { creating = true }
            }
            .sheet(isPresented: $creating) { CustomPlanView(plan: nil) }
            .sheet(item: $editing) { CustomPlanView(plan: $0) }
        }
    }
}

private struct PlanRow: View {
    let plan: FastingPlan
    let selected: Bool
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: 14) {
                Text(plan.ratioLabel)
                    .font(.system(.headline, design: .rounded).monospacedDigit())
                    .foregroundStyle(.white)
                    .frame(width: 64, height: 48)
                    .background(RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(FastingStage.stage(at: plan.fastingHours).color.gradient))

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(plan.name).font(.headline)
                        DifficultyDots(level: plan.difficulty)
                    }
                    Text(plan.summary).font(.caption).foregroundStyle(.secondary).lineLimit(3)
                    Text("Reaches \(FastingStage.stage(at: plan.fastingHours).name)")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(FastingStage.stage(at: plan.fastingHours).color)
                }
                Spacer()
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(selected ? AnyShapeStyle(Theme.accent) : AnyShapeStyle(.tertiary))
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

struct DifficultyDots: View {
    let level: Difficulty

    var body: some View {
        HStack(spacing: 2) {
            ForEach(Difficulty.allCases, id: \.self) { d in
                Circle()
                    .fill(d <= level ? Theme.accent : Color.primary.opacity(0.15))
                    .frame(width: 5, height: 5)
            }
        }
        .accessibilityLabel(level.label)
    }
}

/// Create or edit a custom plan.
struct CustomPlanView: View {
    @Environment(FastingStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    private let existing: FastingPlan?

    @State private var name: String
    @State private var kind: PlanKind
    @State private var fastingHours: Double
    @State private var fastDays: Int
    @State private var calories: Int

    init(plan: FastingPlan?) {
        existing = plan
        _name = State(initialValue: plan?.name ?? "My plan")
        _kind = State(initialValue: plan?.kind ?? .daily)
        _fastingHours = State(initialValue: plan?.fastingHours ?? 17)
        _fastDays = State(initialValue: plan?.fastDaysPerWeek ?? 2)
        _calories = State(initialValue: plan?.fastDayCalories ?? 0)
    }

    private var range: ClosedRange<Double> {
        switch kind {
        case .daily: return 1...23.5
        case .weekly: return 24...24
        case .extended: return 24...168
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Name", text: $name)
                    Picker("Type", selection: $kind) {
                        Text("Daily").tag(PlanKind.daily)
                        Text("Weekly").tag(PlanKind.weekly)
                        Text("Long fast").tag(PlanKind.extended)
                    }
                    .pickerStyle(.segmented)
                }

                switch kind {
                case .daily:
                    Section("Daily split") {
                        Stepper(value: $fastingHours, in: range, step: 0.5) {
                            row("Fasting", "\(FastingPlan.fmt(fastingHours))h")
                        }
                        row("Eating window", "\(FastingPlan.fmt(24 - fastingHours))h")
                        Slider(value: $fastingHours, in: range, step: 0.5)
                    }
                case .weekly:
                    Section("Weekly pattern") {
                        Stepper(value: $fastDays, in: 1...4) {
                            row("Fast days per week", "\(fastDays)")
                        }
                        Stepper(value: $calories, in: 0...800, step: 50) {
                            row("Calories on fast days", calories == 0 ? "Water only" : "≤ \(calories) kcal")
                        }
                    }
                case .extended:
                    Section("Length") {
                        Stepper(value: $fastingHours, in: range, step: 1) {
                            row("Fasting", "\(FastingPlan.fmt(fastingHours))h")
                        }
                        Slider(value: $fastingHours, in: range, step: 1)
                    }
                    Section { SafetyNote().listRowInsets(EdgeInsets()) }
                }

                Section("What you'll reach") {
                    let hours = kind == .weekly ? 24 : fastingHours
                    let stages = FastingStage.all.filter { $0.startHour < hours }
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(stages) { StageIcon(stage: $0, size: 34) }
                        }
                    }
                    Text("Up to \(FastingStage.stage(at: hours).name)").font(.subheadline.weight(.semibold))
                }
            }
            .navigationTitle(existing == nil ? "New plan" : "Edit plan")
            .navigationBarTitleDisplayMode(.inline)
            .onChange(of: kind) { _, newKind in
                switch newKind {
                case .daily: fastingHours = min(fastingHours, 23.5)
                case .weekly: fastingHours = 24
                case .extended: fastingHours = max(fastingHours, 36)
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save(); dismiss() }
                        .bold()
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func row(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value).bold().monospacedDigit()
        }
    }

    private func save() {
        let hours = kind == .weekly ? 24 : fastingHours
        let difficulty: Difficulty = hours <= 14 ? .beginner : hours <= 18 ? .intermediate : hours <= 24 ? .advanced : .expert
        let summary: String
        switch kind {
        case .daily: summary = "Fast \(FastingPlan.fmt(hours))h, eat within \(FastingPlan.fmt(24 - hours))h."
        case .weekly: summary = "\(fastDays) fast day\(fastDays == 1 ? "" : "s") a week" + (calories > 0 ? ", up to \(calories) kcal." : ", water only.")
        case .extended: summary = "A \(FastingPlan.fmt(hours)) hour fast."
        }
        store.addCustomPlan(FastingPlan(
            id: existing?.id ?? "custom-\(UUID().uuidString)",
            name: name.trimmingCharacters(in: .whitespaces),
            fastingHours: hours,
            eatingHours: kind == .daily ? 24 - hours : 0,
            kind: kind,
            difficulty: difficulty,
            summary: summary,
            fastDaysPerWeek: kind == .weekly ? fastDays : nil,
            fastDayCalories: kind == .weekly && calories > 0 ? calories : nil,
            isCustom: true))
    }
}
