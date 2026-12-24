import CoordsDesign
import CoordsPresentation
import SwiftUI

struct WatchCoordinateList: View {
    let card: CoordinateCardModel
    let liveUpdates: LiveUpdatesModel?
    let isRefreshDisabled: Bool
    @Binding var isLiveUpdatesOn: Bool
    let onCycleFormat: @MainActor () -> Void
    let onRefresh: @MainActor () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: CoordsSpacing.compact) {
                WatchCoordinateValue(label: "LATITUDE", text: card.latitudeText)
                WatchCoordinateValue(label: "LONGITUDE", text: card.longitudeText)
                Button(action: onCycleFormat) {
                    VStack(alignment: .leading, spacing: CoordsSpacing.xxSmall) {
                        SectionLabel(card.secondaryFormatName)
                        Text(card.secondaryValueText)
                            .font(CoordsTypography.compactCoordinateDetail)
                            .foregroundStyle(CoordsPalette.inkPrimary)
                            .minimumScaleFactor(CoordsTypography.detailMinimumScale)
                            .lineLimit(2)
                            .contentTransition(.interpolate)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .coordsAnimation(CoordsMotion.formatSwitch, value: card.secondaryFormatName)
                .accessibilityLabel(card.secondaryAccessibilityLabel)
                .accessibilityHint("Switches the coordinate format")
                footnote
                Button(action: onRefresh) {
                    Label("Refresh", systemImage: "arrow.clockwise")
                }
                .tint(CoordsPalette.brand)
                .disabled(isRefreshDisabled)
                if let liveUpdates {
                    LiveUpdatesToggle(endsAt: liveUpdates.endsAt, isOn: $isLiveUpdatesOn)
                }
            }
            .entranceTransition()
        }
        .opacity(card.isRefreshing ? CoordsOpacity.refreshingContent : 1)
        .coordsAnimation(CoordsMotion.dimming, value: card.isRefreshing)
    }

    @ViewBuilder
    private var footnote: some View {
        VStack(alignment: .leading, spacing: CoordsSpacing.xxSmall) {
            if let altitudeText = card.altitudeText {
                Label(altitudeText, systemImage: "mountain.2")
            }
            if let accuracyText = card.accuracyText {
                Text(accuracyText)
            }
            Text("Updated \(card.updatedAt, style: .relative) ago")
        }
        .font(CoordsTypography.caption)
        .foregroundStyle(CoordsPalette.inkSecondary)
    }
}

private struct WatchCoordinateValue: View {
    let label: String
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: CoordsSpacing.xxSmall) {
            SectionLabel(label)
            Text(text)
                .font(CoordsTypography.compactCoordinateValue)
                .foregroundStyle(CoordsPalette.inkPrimary)
                .minimumScaleFactor(CoordsTypography.coordinateMinimumScale)
                .lineLimit(1)
                .contentTransition(.numericText())
                .coordsAnimation(CoordsMotion.valueChange, value: text)
        }
    }
}
