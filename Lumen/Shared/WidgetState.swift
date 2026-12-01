import Foundation

/// The App Group shared by the app and its widgets. It is derived from the bundle ID,
/// so changing the bundle ID in project.yml is all that's needed.
enum AppGroup {
    static var id: String {
        var base = Bundle.main.bundleIdentifier ?? "com.example.lumen"
        if base.hasSuffix(".widgets") { base = String(base.dropLast(".widgets".count)) }
        return "group." + base
    }

    static var defaults: UserDefaults { UserDefaults(suiteName: id) ?? .standard }
}

/// What the widgets need to know. The app writes it whenever something changes.
struct WidgetState: Codable, Equatable {
    var activeFast: ActiveFast?
    var planName: String
    var planRatio: String
    var planHours: Double
    var eatingWindowEnd: Date?

    private static let key = "lumen.widgetState"

    static let placeholder = WidgetState(
        activeFast: ActiveFast(start: .now.addingTimeInterval(-13.5 * 3600), targetHours: 16,
                               planID: "16-8", planName: "Classic 16:8"),
        planName: "Classic 16:8", planRatio: "16:8", planHours: 16, eatingWindowEnd: nil)

    static func load() -> WidgetState? {
        guard let data = AppGroup.defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(WidgetState.self, from: data)
    }

    func save() {
        if let data = try? JSONEncoder().encode(self) {
            AppGroup.defaults.set(data, forKey: Self.key)
        }
    }
}
