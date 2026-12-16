import CoordsDesign
import SwiftUI
import WidgetKit

struct LastLocationWidgetView: View {
    let entry: LastLocationEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        switch family {
        case .accessoryRectangular:
            rectangular
        case .accessoryInline:
            Text(entry.model?.compactText ?? "Open Coords")
        case .accessoryCorner:
            Image(systemName: "location.fill")
                .widgetLabel(entry.model?.compactText ?? "Coords")
        default:
            circular
        }
    }

    private var rectangular: some View {
        VStack(alignment: .leading, spacing: CoordsSpacing.xxSmall) {
            Label("Coords", systemImage: "location.fill")
                .font(CoordsTypography.caption)
                .foregroundStyle(CoordsPalette.accent)
            if let model = entry.model {
                Text(model.latitudeText)
                    .font(CoordsTypography.complicationValue)
                Text(model.longitudeText)
                    .font(CoordsTypography.complicationValue)
            } else {
                Text("Open Coords to get a fix")
                    .font(CoordsTypography.caption)
            }
        }
        .minimumScaleFactor(CoordsTypography.coordinateMinimumScale)
        .lineLimit(1)
        .frame(maxWidth: .infinity, alignment: .leading)
        .widgetAccentable()
    }

    private var circular: some View {
        ZStack {
            AccessoryWidgetBackground()
            Image(systemName: "location.fill")
                .font(CoordsTypography.badgeGlyph)
                .widgetAccentable()
        }
        .accessibilityLabel(entry.model?.compactText ?? "Coords")
    }
}
