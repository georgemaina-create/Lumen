import SwiftUI

struct OnboardingView: View {
    @Environment(FastingStore.self) private var store
    @State private var page = 0
    @State private var agreed = false
    @State private var demo = 0.0

    var body: some View {
        VStack {
            TabView(selection: $page) {
                welcome.tag(0)
                stages.tag(1)
                safety.tag(2)
                choosePlan.tag(3)
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))

            Button(page == 3 ? "Start using Lumen" : "Continue") {
                if page < 3 {
                    withAnimation { page += 1 }
                } else {
                    NotificationManager.shared.requestPermission()
                    store.hasOnboarded = true
                }
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(page == 2 && !agreed)
            .opacity(page == 2 && !agreed ? 0.5 : 1)
            .padding()
        }
        .background(GlowBackground(color: FastingStage.stage(at: demo * 24).color))
    }

    private var welcome: some View {
        VStack(spacing: 24) {
            Spacer()
            ProgressRing(progress: demo, targetHours: 24) {
                Image(systemName: "flame.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(Theme.brandGradient)
            }
            .frame(maxWidth: 260)
            .onAppear {
                withAnimation(.easeInOut(duration: 3)) { demo = 1 }
            }
            Text("Lumen").font(.system(size: 44, weight: .bold, design: .rounded))
            Text("A calm, honest fasting tracker. Every plan, your own setups, and a live view of what your body is doing.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 32)
            Spacer()
        }
    }

    private var stages: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("See every stage").font(.largeTitle.bold())
            Text("As your fast goes on, Lumen shows what's happening inside and how sure the science is.")
                .foregroundStyle(.secondary)
            ForEach(FastingStage.all.prefix(6)) { stage in
                HStack(spacing: 12) {
                    StageIcon(stage: stage, size: 36)
                    VStack(alignment: .leading) {
                        Text(stage.name).font(.headline)
                        Text(stage.headline).font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text("\(FastingPlan.fmt(stage.startHour))h").font(.caption.monospacedDigit()).foregroundStyle(.secondary)
                }
            }
            Spacer()
        }
        .padding(28)
    }

    private var safety: some View {
        VStack(alignment: .leading, spacing: 16) {
            Image(systemName: "heart.text.square.fill").font(.system(size: 48)).foregroundStyle(Theme.accent)
            Text("Fast safely").font(.largeTitle.bold())
            Text("Please talk to a doctor before fasting if you:").font(.headline)
            VStack(alignment: .leading, spacing: 8) {
                ForEach(["Are pregnant or breastfeeding",
                         "Are under 18 or underweight",
                         "Have diabetes or take medication for blood sugar or blood pressure",
                         "Have or had an eating disorder",
                         "Have any other medical condition"], id: \.self) { item in
                    Label(item, systemImage: "exclamationmark.circle").font(.subheadline)
                }
            }
            Toggle("I understand Lumen is not medical advice", isOn: $agreed)
                .font(.subheadline.weight(.semibold))
                .padding(.top, 8)
            Spacer()
        }
        .padding(28)
    }

    private var choosePlan: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Pick a plan").font(.largeTitle.bold())
            Text("You can change it, or build your own, any time.").foregroundStyle(.secondary)
            ScrollView {
                VStack(spacing: 10) {
                    ForEach(FastingPlan.presets.filter { $0.kind == .daily }) { plan in
                        let selected = store.selectedPlanID == plan.id
                        Button { store.selectedPlanID = plan.id } label: {
                            HStack {
                                Text(plan.ratioLabel).font(.system(.headline, design: .rounded)).frame(width: 60)
                                VStack(alignment: .leading) {
                                    Text(plan.name).font(.headline)
                                    Text(plan.difficulty.label).font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(Theme.accent)
                            }
                            .padding()
                            .background(RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(selected ? Theme.accent.opacity(0.14) : Color(.secondarySystemGroupedBackground)))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(28)
    }
}
