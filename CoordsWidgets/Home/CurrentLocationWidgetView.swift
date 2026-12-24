import CoordsDesign
import CoordsPresentation
import SwiftUI
import WidgetKit

struct CurrentLocationWidgetView: View {
    let model: LocationWidgetModel?
    @Environment(\.widgetFamily) private var family

    var body: some View {
        if let model {
            switch family {
            case .systemLarge:
                LargeLocationView(model: model)
            case .systemMedium:
                MediumLocationView(model: model)
            default:
                SmallLocationView(model: model)
            }
        } else {
            EmptyLocationView()
        }
    }
}

private struct SmallLocationView: View {
    let model: LocationWidgetModel

    var body: some View {
        VStack(alignment: .leading, spacing: CoordsSpacing.small) {
            WidgetTitle()
            Spacer(minLength: 0)
            CoordinatePair(model: model, font: CoordsTypography.widgetSmallValue)
            Spacer(minLength: 0)
            VStack(alignment: .leading, spacing: 0) {
                FixFootnote(model: model)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct MediumLocationView: View {
    let model: LocationWidgetModel

    var body: some View {
        VStack(alignment: .leading, spacing: CoordsSpacing.small) {
            WidgetHeader(model: model)
            Spacer(minLength: 0)
            CoordinatePair(model: model, font: CoordsTypography.widgetMediumValue)
            Spacer(minLength: 0)
            if let detail = model.details.first {
                DetailValue(detail: detail)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct LargeLocationView: View {
    let model: LocationWidgetModel

    var body: some View {
        VStack(alignment: .leading, spacing: CoordsSpacing.compact) {
            WidgetHeader(model: model)
            CoordinatePair(model: model, font: CoordsTypography.widgetLargeValue)
            Divider()
            ForEach(model.details) { detail in
                VStack(alignment: .leading, spacing: CoordsSpacing.xxSmall) {
                    SectionLabel(detail.name)
                    DetailValue(detail: detail)
                }
            }
            Spacer(minLength: 0)
            if let altitudeText = model.altitudeText {
                Label(altitudeText, systemImage: "mountain.2")
                    .font(CoordsTypography.caption)
                    .foregroundStyle(CoordsPalette.inkSecondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

private struct EmptyLocationView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: CoordsSpacing.small) {
            WidgetTitle()
            Spacer(minLength: 0)
            Text("Open Coords to get your first fix")
                .font(CoordsTypography.caption)
                .foregroundStyle(CoordsPalette.inkSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

private struct WidgetTitle: View {
    var body: some View {
        Label("Coords", systemImage: "location.fill")
            .font(CoordsTypography.widgetTitle)
            .foregroundStyle(CoordsPalette.accent)
            .widgetAccentable()
    }
}

private struct WidgetHeader: View {
    let model: LocationWidgetModel

    var body: some View {
        HStack(spacing: CoordsSpacing.xxSmall) {
            WidgetTitle()
            Spacer(minLength: CoordsSpacing.small)
            FixSummary(model: model)
        }
    }
}

private struct CoordinatePair: View {
    let model: LocationWidgetModel
    let font: Font

    var body: some View {
        VStack(alignment: .leading, spacing: CoordsSpacing.xxSmall) {
            Text(model.latitudeText)
            Text(model.longitudeText)
        }
        .font(font)
        .foregroundStyle(CoordsPalette.inkPrimary)
        .minimumScaleFactor(CoordsTypography.coordinateMinimumScale)
        .lineLimit(1)
    }
}

private struct DetailValue: View {
    let detail: LocationWidgetModel.Detail

    var body: some View {
        Text(detail.value)
            .font(CoordsTypography.coordinateDetail)
            .foregroundStyle(CoordsPalette.inkPrimary)
            .minimumScaleFactor(CoordsTypography.detailMinimumScale)
            .lineLimit(1)
    }
}

private struct FixFootnote: View {
    let model: LocationWidgetModel

    var body: some View {
        Group {
            if let accuracyText = model.accuracyText {
                Text(accuracyText)
            }
            Text(model.fixTimeText)
        }
        .fixFootnoteStyle()
    }
}

private struct FixSummary: View {
    let model: LocationWidgetModel

    var body: some View {
        HStack(spacing: CoordsSpacing.xxSmall) {
            Text(model.fixTimeText)
            if let accuracyText = model.accuracyText {
                Text("·")
                Text(accuracyText)
            }
        }
        .fixFootnoteStyle()
    }
}

private extension View {
    func fixFootnoteStyle() -> some View {
        font(CoordsTypography.widgetFootnote)
            .foregroundStyle(CoordsPalette.inkSecondary)
            .lineLimit(1)
            .minimumScaleFactor(CoordsTypography.detailMinimumScale)
    }
}
