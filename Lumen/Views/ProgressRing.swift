import SwiftUI

/// The main fasting ring. Colour bands follow the body stages and each stage
/// has a marker on the ring that lights up once it is reached.
struct ProgressRing<Center: View>: View {
    let progress: Double
    let targetHours: Double
    var gradient: Gradient? = nil
    var showStageMarkers = true
    var lineWidth: CGFloat = 24
    @ViewBuilder var center: Center

    private var elapsedHours: Double { progress * targetHours }

    var body: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            let radius = size / 2 - lineWidth / 2

            ZStack {
                Circle()
                    .stroke(Color.primary.opacity(0.07), lineWidth: lineWidth)
                    .padding(lineWidth / 2)

                Circle()
                    .trim(from: 0, to: min(max(progress, 0.0001), 1))
                    .stroke(AngularGradient(gradient: gradient ?? Theme.stageGradient(targetHours: targetHours),
                                            center: .center),
                            style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .padding(lineWidth / 2)
                    .shadow(color: FastingStage.stage(at: elapsedHours).color.opacity(0.35), radius: 12)

                // Second lap once you pass the goal.
                if progress > 1 {
                    Circle()
                        .trim(from: 0, to: min(progress - 1, 1))
                        .stroke(Color.white.opacity(0.45),
                                style: StrokeStyle(lineWidth: lineWidth * 0.35, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .padding(lineWidth / 2)
                }

                if showStageMarkers {
                    ForEach(FastingStage.all.filter { $0.startHour > 0 && $0.startHour < targetHours }) { stage in
                        let angle = stage.startHour / targetHours * 360
                        let reached = elapsedHours >= stage.startHour
                        StageMarker(stage: stage, reached: reached, size: lineWidth + 6)
                            .rotationEffect(.degrees(-angle))
                            .offset(y: -radius)
                            .rotationEffect(.degrees(angle))
                    }
                }

                center
                    .padding(lineWidth * 1.6)
            }
            .frame(width: size, height: size)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(1, contentMode: .fit)
        .animation(.easeInOut(duration: 0.6), value: progress)
    }
}

private struct StageMarker: View {
    let stage: FastingStage
    let reached: Bool
    let size: CGFloat

    var body: some View {
        ZStack {
            Circle()
                .fill(reached ? stage.color : Color(.systemGray5))
                .overlay(Circle().stroke(Color(.systemBackground), lineWidth: 2.5))
            Image(systemName: stage.symbol)
                .font(.system(size: size * 0.42, weight: .bold))
                .foregroundStyle(reached ? .white : .secondary)
        }
        .frame(width: size, height: size)
        .scaleEffect(reached ? 1 : 0.85)
        .animation(.spring(duration: 0.5, bounce: 0.4), value: reached)
        .accessibilityLabel("\(stage.name), \(reached ? "reached" : "not reached yet")")
    }
}

/// A round, coloured icon for a stage.
struct StageIcon: View {
    let stage: FastingStage
    var size: CGFloat = 48
    var active = false
    var dimmed = false

    var body: some View {
        ZStack {
            Circle()
                .fill(dimmed ? AnyShapeStyle(Color(.systemGray5)) : AnyShapeStyle(stage.color.gradient))
            if active {
                Circle()
                    .stroke(stage.color.opacity(0.5), lineWidth: 3)
                    .padding(-5)
            }
            Image(systemName: stage.symbol)
                .font(.system(size: size * 0.44, weight: .semibold))
                .foregroundStyle(dimmed ? AnyShapeStyle(.secondary) : AnyShapeStyle(.white))
                .symbolEffect(.pulse, options: .repeating, isActive: active)
        }
        .frame(width: size, height: size)
    }
}
