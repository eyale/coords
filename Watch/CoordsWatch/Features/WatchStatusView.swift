import CoordsDesign
import CoordsPresentation
import SwiftUI

struct WatchStatusView: View {
    let status: StatusMessage
    let action: @MainActor () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: CoordsSpacing.small) {
                IconBadge(
                    systemImage: status.systemImage,
                    style: .tinted(CoordsPalette.accent),
                    diameter: CoordsMetrics.watchStatusIcon,
                    glyphFont: CoordsTypography.badgeGlyph
                )
                Text(status.title)
                    .font(CoordsTypography.statusText)
                    .foregroundStyle(CoordsPalette.inkPrimary)
                Text(status.message)
                    .font(CoordsTypography.caption)
                    .foregroundStyle(CoordsPalette.inkSecondary)
                    .multilineTextAlignment(.center)
                Button(status.actionTitle, action: action)
                    .tint(CoordsPalette.brand)
            }
        }
    }
}
