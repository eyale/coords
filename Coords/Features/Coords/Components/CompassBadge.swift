import CoordsDesign
import CoordsPresentation
import SwiftUI

struct CompassBadge: View {
    let model: HeadingBadgeModel

    var body: some View {
        HStack(spacing: CoordsSpacing.small) {
            IconBadge(
                systemImage: "location.north.fill",
                style: .tinted(CoordsPalette.accent),
                diameter: CoordsMetrics.badgeIcon,
                glyphFont: CoordsTypography.badgeGlyph
            )
            .rotationEffect(.degrees(model.northArrowRotationDegrees))
            .coordsAnimation(CoordsMotion.compassTurn, value: model.northArrowRotationDegrees)
            Text(model.text)
                .font(CoordsTypography.badgeValue)
                .foregroundStyle(CoordsPalette.inkPrimary)
                .contentTransition(.numericText())
        }
        .padding(.leading, CoordsSpacing.xSmall)
        .padding(.trailing, CoordsSpacing.compact)
        .padding(.vertical, CoordsSpacing.xSmall)
        .background(CoordsPalette.card.opacity(CoordsOpacity.badgeBackground), in: Capsule())
        .coordsShadow(CoordsElevation.badge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(model.accessibilityLabel)
    }
}
