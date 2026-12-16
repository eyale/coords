import CoordsDesign
import SwiftUI

struct WatchLocatingView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: CoordsSpacing.medium) {
            ZStack {
                PulsingRings(diameter: CoordsMetrics.watchStatusIcon, color: CoordsPalette.brand)
                IconBadge(
                    systemImage: "location.fill",
                    style: .gradient,
                    diameter: CoordsMetrics.watchStatusIcon,
                    glyphFont: CoordsTypography.badgeGlyph
                )
                .symbolEffect(.pulse, isActive: !reduceMotion)
            }
            Text("Locating…")
                .font(CoordsTypography.statusText)
                .foregroundStyle(CoordsPalette.inkPrimary)
        }
        .accessibilityElement(children: .combine)
    }
}
