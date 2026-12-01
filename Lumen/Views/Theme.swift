import SwiftUI

enum Theme {
    static let accent = Color(red: 0.91, green: 0.27, blue: 0.45)
    static let eating = Color(red: 0.30, green: 0.75, blue: 0.50)

    static let brandGradient = LinearGradient(
        colors: [Color(red: 0.98, green: 0.62, blue: 0.25), accent, Color(red: 0.50, green: 0.33, blue: 0.88)],
        startPoint: .topLeading, endPoint: .bottomTrailing)

    /// Gradient whose colour bands line up with where each stage starts within the goal.
    static func stageGradient(targetHours: Double) -> Gradient {
        let target = max(targetHours, 1)
        var stops = FastingStage.all
            .filter { $0.startHour < target }
            .map { Gradient.Stop(color: $0.color, location: $0.startHour / target) }
        if let last = stops.last { stops.append(.init(color: last.color, location: 1)) }
        return Gradient(stops: stops)
    }
}

/// A soft glow behind screens, tinted by the current stage.
struct GlowBackground: View {
    var color: Color

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
            RadialGradient(colors: [color.opacity(0.28), .clear], center: .top, startRadius: 20, endRadius: 520)
        }
        .ignoresSafeArea()
        .animation(.easeInOut(duration: 1.2), value: color)
    }
}

struct Card<Content: View>: View {
    var tint: Color? = nil
    @ViewBuilder var content: Content

    var body: some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(18)
            .background {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color(.secondarySystemGroupedBackground))
                    .overlay {
                        if let tint {
                            RoundedRectangle(cornerRadius: 24, style: .continuous).fill(tint.opacity(0.10))
                        }
                    }
            }
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    var color: Color = Theme.accent

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .foregroundStyle(.white)
            .background(Capsule().fill(color.gradient))
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(duration: 0.25), value: configuration.isPressed)
    }
}

extension Date {
    var timeLabel: String { formatted(date: .omitted, time: .shortened) }

    var dayTimeLabel: String {
        if Calendar.current.isDateInToday(self) { return "Today, \(timeLabel)" }
        if Calendar.current.isDateInYesterday(self) { return "Yesterday, \(timeLabel)" }
        if Calendar.current.isDateInTomorrow(self) { return "Tomorrow, \(timeLabel)" }
        return formatted(.dateTime.weekday(.abbreviated).hour().minute())
    }
}
