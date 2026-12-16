import CoordsPresentation
import SwiftUI

/// Small compass in the header: an arrow that points to north, plus the heading text.
struct CompassBadge: View {
    let heading: Double
    /// Unwrapped angle so the arrow turns the short way across 0°/360°.
    @State private var angle: Double = 0

    var body: some View {
        HStack(spacing: Theme.Spacing.s) {
            Image(systemName: "location.north.fill")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Theme.Colors.coral)
                .rotationEffect(.degrees(-angle))
                .frame(width: 28, height: 28)
                .background(Theme.Colors.coral.opacity(0.12), in: Circle())
            Text(CoordinateFormatter.heading(heading))
                .font(.subheadline.monospacedDigit().weight(.semibold))
                .foregroundStyle(Theme.Colors.inkPrimary)
                .contentTransition(.numericText())
        }
        .padding(.leading, 6)
        .padding(.trailing, 12)
        .padding(.vertical, 6)
        .background(Theme.Colors.card.opacity(0.7), in: Capsule())
        .shadow(color: .black.opacity(0.05), radius: 6, y: 3)
        .onAppear { angle = heading }
        .onChange(of: heading) { _, new in
            var delta = (new - angle).truncatingRemainder(dividingBy: 360)
            if delta > 180 { delta -= 360 }
            if delta < -180 { delta += 360 }
            withAnimation(.smooth(duration: 0.3)) { angle += delta }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Heading \(CoordinateFormatter.heading(heading))")
    }
}
