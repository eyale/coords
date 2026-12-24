import SwiftUI

public struct PulsingRings: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let diameter: CGFloat
    let color: Color

    public init(diameter: CGFloat, color: Color) {
        self.diameter = diameter
        self.color = color
    }

    public var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { context in
            let elapsed = context.date.timeIntervalSinceReferenceDate
            ZStack {
                ForEach(0..<CoordsMotion.pulseRingCount, id: \.self) { ringIndex in
                    ring(progress: progress(at: elapsed, ringIndex: ringIndex))
                }
            }
        }
        .accessibilityHidden(true)
    }

    private func progress(at elapsed: TimeInterval, ringIndex: Int) -> Double {
        let ringOffset = Double(ringIndex) / Double(CoordsMotion.pulseRingCount)
        return (elapsed / CoordsMotion.pulsePeriod + ringOffset).truncatingRemainder(dividingBy: 1)
    }

    private func ring(progress: Double) -> some View {
        Circle()
            .stroke(color, lineWidth: CoordsMetrics.ringLineWidth)
            .frame(width: diameter, height: diameter)
            .scaleEffect(1 + progress * CoordsMotion.pulseGrowth)
            .opacity((1 - progress) * CoordsOpacity.ring)
    }
}
