import SwiftUI

@main
struct LumenApp: App {
    @State private var store = FastingStore.shared

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .tint(Theme.accent)
        }
    }
}

enum AppTab: Hashable {
    case fast, body, plans, progress, settings
}

struct RootView: View {
    @Environment(FastingStore.self) private var store
    @Environment(\.scenePhase) private var scenePhase
    @State private var tab = AppTab.fast

    var body: some View {
        if store.hasOnboarded {
            TabView(selection: $tab) {
                TimerView()
                    .tabItem { Label("Fast", systemImage: "timer") }
                    .tag(AppTab.fast)
                StagesView()
                    .tabItem { Label("Body", systemImage: "figure.mind.and.body") }
                    .tag(AppTab.body)
                PlansView()
                    .tabItem { Label("Plans", systemImage: "square.grid.2x2") }
                    .tag(AppTab.plans)
                HistoryView()
                    .tabItem { Label("Progress", systemImage: "chart.bar.fill") }
                    .tag(AppTab.progress)
                SettingsView()
                    .tabItem { Label("Settings", systemImage: "gearshape") }
                    .tag(AppTab.settings)
            }
            // Tapping a widget or the live timer opens the Fast tab.
            .onOpenURL { _ in tab = .fast }
            // Keep widgets and the live timer's stage current whenever the app is opened.
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { store.refreshExternal() }
            }
        } else {
            OnboardingView()
        }
    }
}
