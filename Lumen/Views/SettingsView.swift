import SwiftUI

struct SettingsView: View {
    @Environment(FastingStore.self) private var store
    @State private var confirmReset = false
    @State private var showImport = false

    private let weekdays = Calendar.current.shortWeekdaySymbols // index 0 = Sunday (weekday 1)

    var body: some View {
        @Bindable var store = store

        NavigationStack {
            Form {
                Section {
                    LabeledContent("Current plan", value: "\(store.selectedPlan.name) (\(store.selectedPlan.ratioLabel))")
                }

                Section {
                    HStack(spacing: 6) {
                        ForEach(1...7, id: \.self) { day in
                            let on = store.weeklyFastDays.contains(day)
                            Button {
                                if on { store.weeklyFastDays.remove(day) } else { store.weeklyFastDays.insert(day) }
                            } label: {
                                Text(String(weekdays[day - 1].prefix(2)))
                                    .font(.subheadline.weight(.semibold))
                                    .frame(maxWidth: .infinity, minHeight: 40)
                                    .background(Circle().fill(on ? Theme.accent : Color.primary.opacity(0.08)))
                                    .foregroundStyle(on ? .white : .primary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                } header: {
                    Text("Fast days (weekly plans)")
                } footer: {
                    if let n = store.selectedPlan.fastDaysPerWeek, store.weeklyFastDays.count != n {
                        Text("Your plan suggests \(n) fast day\(n == 1 ? "" : "s") a week. You've picked \(store.weeklyFastDays.count). Keep them non-consecutive if you can.")
                    } else {
                        Text("Used by 5:2, 4:3 and your own weekly plans.")
                    }
                }

                Section("Notifications") {
                    Toggle("New body stage reached", isOn: $store.notifyStages)
                    Toggle("Fasting goal reached", isOn: $store.notifyGoal)
                    Toggle("Eating window closing", isOn: $store.notifyEatingWindow)
                    Button("Allow notifications") { NotificationManager.shared.requestPermission() }
                }
                .onChange(of: store.notifyStages) { reschedule() }
                .onChange(of: store.notifyGoal) { reschedule() }

                Section {
                    Toggle("Live timer on Lock Screen", isOn: $store.liveActivity)
                } header: {
                    Text("Lock Screen and widgets")
                } footer: {
                    Text("Shows your fast on the Lock Screen and in the Dynamic Island while it runs. To add a widget, touch and hold your Home Screen or Lock Screen, tap Edit, then add Lumen.")
                }

                Section {
                    Button("Import from Lumen web", systemImage: "square.and.arrow.down") { showImport = true }
                } footer: {
                    Text("Used the web version? On its Progress tab tap Copy backup, then paste it here.")
                }

                Section("About fasting safely") {
                    Text("Fasting is not suitable for everyone. Don't fast without medical advice if you are pregnant or breastfeeding, under 18, underweight, have diabetes or take blood-sugar or blood-pressure medication, or have a history of eating disorders.")
                        .font(.footnote)
                    Text("Body stage timings are typical averages based on published research. Lumen does not give medical advice.")
                        .font(.footnote).foregroundStyle(.secondary)
                }

                Section {
                    Button("Reset all data", role: .destructive) { confirmReset = true }
                } footer: {
                    Text("All data stays on this iPhone. Lumen has no account, ads or paywall.")
                }
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showImport) { ImportBackupSheet() }
            .confirmationDialog("Delete all fasts and custom plans?", isPresented: $confirmReset, titleVisibility: .visible) {
                Button("Delete everything", role: .destructive) { store.resetAll() }
            }
        }
    }

    private func reschedule() {
        if let fast = store.activeFast {
            NotificationManager.shared.scheduleFastNotifications(for: fast, store: store)
        }
    }
}
