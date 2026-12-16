import CoordsDesign
import SwiftUI

struct LocatingView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: CoordsSpacing.large) {
            ZStack {
                PulsingRings(diameter: CoordsMetrics.statusIcon, color: CoordsPalette.brand)
                IconBadge(
                    systemImage: "location.fill",
                    style: .gradient,
                    diameter: CoordsMetrics.statusIcon,
                    glyphFont: CoordsTypography.statusGlyph
                )
                .symbolEffect(.pulse, isActive: !reduceMotion)
            }
            .frame(width: CoordsMetrics.pulseArea, height: CoordsMetrics.pulseArea)
            Text("Locating…")
                .font(CoordsTypography.statusText)
                .foregroundStyle(CoordsPalette.inkPrimary)
        }
        .accessibilityElement(children: .combine)
    }
}
