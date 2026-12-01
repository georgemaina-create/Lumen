import SwiftUI

@main
struct LumenApp: App {
    @State private var store = FastingStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .tint(Theme.accent)
        }
    }
}

struct RootView: View {
    @Environment(FastingStore.self) private var store

    var body: some View {
        if store.hasOnboarded {
            TabView {
                TimerView()
                    .tabItem { Label("Fast", systemImage: "timer") }
                StagesView()
                    .tabItem { Label("Body", systemImage: "figure.mind.and.body") }
                PlansView()
                    .tabItem { Label("Plans", systemImage: "square.grid.2x2") }
                HistoryView()
                    .tabItem { Label("Progress", systemImage: "chart.bar.fill") }
                SettingsView()
                    .tabItem { Label("Settings", systemImage: "gearshape") }
            }
        } else {
            OnboardingView()
        }
    }
}
