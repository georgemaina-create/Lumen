import SwiftUI
import Charts

struct HistoryView: View {
    @Environment(FastingStore.self) private var store
    @State private var editing: FastRecord?
    @State private var addingPast = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        StatTile(title: "Streak", value: "\(store.currentStreak) day\(store.currentStreak == 1 ? "" : "s")",
                                 systemImage: "flame.fill", color: .orange)
                        StatTile(title: "Goals hit", value: "\(store.completedFasts) / \(store.history.count)",
                                 systemImage: "checkmark.seal.fill", color: Theme.accent)
                        StatTile(title: "Average", value: store.averageFast.short,
                                 systemImage: "chart.line.uptrend.xyaxis", color: .purple)
                        StatTile(title: "Longest", value: store.longestFast.short,
                                 systemImage: "trophy.fill", color: .blue)
                    }
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
                }

                Section("Last 7 days") {
                    WeekChart(days: store.recentDays(7), goal: store.selectedPlan.fastingHours)
                        .frame(height: 190)
                        .padding(.vertical, 8)
                    HStack {
                        Text("Total fasting")
                        Spacer()
                        Text("\(Int(store.totalFastingHours)) hours").bold()
                    }
                    .font(.subheadline)
                }

                Section("History") {
                    if store.history.isEmpty {
                        ContentUnavailableView("No fasts yet", systemImage: "timer",
                                               description: Text("Finished fasts show up here."))
                    }
                    ForEach(store.history) { record in
                        Button { editing = record } label: { HistoryRow(record: record) }
                            .buttonStyle(.plain)
                            .swipeActions {
                                Button("Delete", role: .destructive) { store.delete(record) }
                            }
                    }
                }
            }
            .navigationTitle("Progress")
            .toolbar {
                Button("Add past fast", systemImage: "plus") { addingPast = true }
            }
            .sheet(item: $editing) { EditFastView(record: $0, isNew: false) }
            .sheet(isPresented: $addingPast) {
                EditFastView(record: FastRecord(start: .now.addingTimeInterval(-16 * 3600), end: .now,
                                                targetHours: store.selectedPlan.fastingHours,
                                                planName: store.selectedPlan.name),
                             isNew: true)
            }
        }
    }
}

private struct StatTile: View {
    let title: String
    let value: String
    let systemImage: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: systemImage).foregroundStyle(color)
            Text(value).font(.title3.bold()).lineLimit(1).minimumScaleFactor(0.6)
            Text(title).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Color(.secondarySystemGroupedBackground)))
    }
}

private struct WeekChart: View {
    let days: [FastingStore.DayTotal]
    let goal: Double

    var body: some View {
        Chart {
            ForEach(days) { day in
                BarMark(x: .value("Day", day.day, unit: .day),
                        y: .value("Hours", day.hours))
                    .foregroundStyle(day.reachedGoal
                                     ? AnyShapeStyle(FastingStage.stage(at: day.hours).color.gradient)
                                     : AnyShapeStyle(Color.gray.opacity(0.4)))
                    .cornerRadius(6)
            }
            RuleMark(y: .value("Goal", goal))
                .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
                .foregroundStyle(Theme.accent)
                .annotation(position: .top, alignment: .leading) {
                    Text("Goal \(FastingPlan.fmt(goal))h").font(.caption2).foregroundStyle(Theme.accent)
                }
        }
        .chartXAxis {
            AxisMarks(values: .stride(by: .day)) { _ in
                AxisValueLabel(format: .dateTime.weekday(.narrow))
            }
        }
        .chartYAxis {
            AxisMarks { value in
                AxisGridLine()
                AxisValueLabel { if let h = value.as(Double.self) { Text("\(Int(h))h") } }
            }
        }
    }
}

private struct HistoryRow: View {
    let record: FastRecord

    var body: some View {
        HStack(spacing: 12) {
            StageIcon(stage: record.deepestStage, size: 40)
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(record.duration.short).font(.headline)
                    if record.reachedGoal {
                        Image(systemName: "checkmark.seal.fill").foregroundStyle(Theme.accent).font(.caption)
                    }
                    if let mood = record.mood { Text(mood.emoji) }
                }
                Text("\(record.start.formatted(.dateTime.month(.abbreviated).day().hour().minute())) · \(record.planName)")
                    .font(.caption).foregroundStyle(.secondary)
                if !record.note.isEmpty {
                    Text(record.note).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                }
            }
            Spacer()
            Text("\(Int(record.hours / max(record.targetHours, 0.1) * 100))%")
                .font(.caption.monospacedDigit().weight(.semibold))
                .foregroundStyle(record.reachedGoal ? Theme.accent : .secondary)
        }
        .contentShape(Rectangle())
    }
}

/// Edit a saved fast, or log one you forgot to track.
struct EditFastView: View {
    @Environment(FastingStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var record: FastRecord
    let isNew: Bool

    init(record: FastRecord, isNew: Bool) {
        _record = State(initialValue: record)
        self.isNew = isNew
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        StageIcon(stage: record.deepestStage, size: 44)
                        VStack(alignment: .leading) {
                            Text(record.duration.short).font(.title2.bold())
                            Text("Reached \(record.deepestStage.name)").font(.caption).foregroundStyle(record.deepestStage.color)
                        }
                    }
                }
                Section("Times") {
                    DatePicker("Started", selection: $record.start, in: ...record.end)
                    DatePicker("Ended", selection: $record.end, in: record.start...Date.now)
                    Stepper(value: $record.targetHours, in: 1...168) {
                        HStack { Text("Goal"); Spacer(); Text("\(FastingPlan.fmt(record.targetHours))h").bold() }
                    }
                }
                Section("Journal") {
                    MoodPicker(mood: $record.mood)
                    TextField("Notes", text: $record.note, axis: .vertical).lineLimit(2...6)
                }
                if !isNew {
                    Section {
                        Button("Delete fast", role: .destructive) {
                            store.delete(record)
                            dismiss()
                        }
                    }
                }
            }
            .navigationTitle(isNew ? "Log a fast" : "Edit fast")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if isNew { store.addPastFast(record) } else { store.update(record) }
                        dismiss()
                    }
                    .bold()
                }
            }
        }
    }
}
