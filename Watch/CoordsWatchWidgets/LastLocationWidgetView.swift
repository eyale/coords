import CoordsDesign
import CoordsPresentation
import SwiftUI
import WidgetKit

struct LastLocationWidgetView: View {
    let model: CoordinateComplicationModel?
    @Environment(\.widgetFamily) private var family

    var body: some View {
        switch family {
        case .accessoryRectangular:
            RectangularLocationView(model: model)
        case .accessoryInline:
            Text(model?.pairText ?? "Open Coords")
        case .accessoryCorner:
            Image(systemName: "location.fill")
                .widgetLabel(model?.pairText ?? "Coords")
        default:
            CircularLocationView(model: model)
        }
    }
}

private struct RectangularLocationView: View {
    let model: CoordinateComplicationModel?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let model {
                HStack(spacing: CoordsSpacing.xxSmall) {
                    Image(systemName: "location.fill")
                    if let accuracyText = model.accuracyText {
                        Text(accuracyText)
                    }
                    Text(model.fixTimeText)
                }
                .font(CoordsTypography.widgetFootnote)
                .foregroundStyle(CoordsPalette.accent)
                .widgetAccentable()
                Text(model.latitudeText)
                    .font(CoordsTypography.complicationValue)
                Text(model.longitudeText)
                    .font(CoordsTypography.complicationValue)
            } else {
                Label("Coords", systemImage: "location.fill")
                    .font(CoordsTypography.widgetFootnote)
                    .foregroundStyle(CoordsPalette.accent)
                    .widgetAccentable()
                Text("Open Coords to get a fix")
                    .font(CoordsTypography.caption)
            }
        }
        .minimumScaleFactor(CoordsTypography.coordinateMinimumScale)
        .lineLimit(1)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct CircularLocationView: View {
    let model: CoordinateComplicationModel?

    var body: some View {
        ZStack {
            AccessoryWidgetBackground()
            if let model {
                VStack(spacing: 0) {
                    Text(model.shortLatitudeText)
                    Text(model.shortLongitudeText)
                }
                .font(CoordsTypography.complicationCircularValue)
                .minimumScaleFactor(CoordsTypography.coordinateMinimumScale)
                .lineLimit(1)
                .padding(.horizontal, CoordsSpacing.xxSmall)
                .widgetAccentable()
            } else {
                Image(systemName: "location.fill")
                    .font(CoordsTypography.badgeGlyph)
                    .widgetAccentable()
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(model?.pairText ?? "Coords")
    }
}
