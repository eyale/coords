import AppIntents
import CoordsDesign
import CoordsPresentation
import SwiftUI
import WidgetKit

struct LiveCoordinateView: View {
    let model: CoordinateComplicationModel
    let endsAt: Date
    let isEnded: Bool

    var body: some View {
        if #available(iOS 18, *) {
            FamilyAwareLiveCoordinateView(model: model, endsAt: endsAt, isEnded: isEnded)
        } else {
            LockScreenLiveCoordinateView(model: model, endsAt: endsAt, isEnded: isEnded)
        }
    }
}

@available(iOS 18, *)
private struct FamilyAwareLiveCoordinateView: View {
    let model: CoordinateComplicationModel
    let endsAt: Date
    let isEnded: Bool
    @Environment(\.activityFamily) private var family

    var body: some View {
        switch family {
        case .small:
            LiveCoordinatePair(model: model, font: CoordsTypography.widgetSmallValue)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(CoordsSpacing.small)
        default:
            LockScreenLiveCoordinateView(model: model, endsAt: endsAt, isEnded: isEnded)
        }
    }
}

private struct LockScreenLiveCoordinateView: View {
    let model: CoordinateComplicationModel
    let endsAt: Date
    let isEnded: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: CoordsSpacing.compact) {
            LiveCoordinatePair(model: model, font: CoordsTypography.widgetLargeValue)
                .foregroundStyle(CoordsPalette.inkPrimary)
            LiveCoordinateFooter(model: model, endsAt: endsAt, isEnded: isEnded)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(CoordsSpacing.medium)
    }
}

struct LiveCoordinatePair: View {
    let model: CoordinateComplicationModel
    let font: Font

    var body: some View {
        VStack(alignment: .leading, spacing: CoordsSpacing.xxSmall) {
            Text(model.latitudeText)
            Text(model.longitudeText)
        }
        .font(font)
        .minimumScaleFactor(CoordsTypography.coordinateMinimumScale)
        .lineLimit(1)
        .contentTransition(.numericText())
    }
}

struct LiveCoordinateFooter: View {
    let model: CoordinateComplicationModel
    let endsAt: Date
    let isEnded: Bool

    var body: some View {
        HStack(spacing: CoordsSpacing.small) {
            Group {
                if let accuracyText = model.accuracyText {
                    Text(accuracyText)
                }
                if isEnded {
                    Text("Ended")
                } else {
                    Text("Live until \(endsAt, style: .time)")
                }
            }
            .foregroundStyle(.secondary)
            Spacer(minLength: CoordsSpacing.small)
            Button("Stop", intent: StopLiveUpdatesIntent())
                .tint(CoordsPalette.accent)
        }
        .font(CoordsTypography.caption)
    }
}
