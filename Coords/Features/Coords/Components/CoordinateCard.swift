import CoordsDesign
import CoordsPresentation
import SwiftUI

struct CoordinateCard: View {
    let model: CoordinateCardModel
    let onCopy: @MainActor () -> Void
    let onCycleFormat: @MainActor () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: CoordsSpacing.large) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: CoordsSpacing.large) {
                    CoordinateValue(label: "LATITUDE", text: model.latitudeText)
                    CoordinateValue(label: "LONGITUDE", text: model.longitudeText)
                }
                Spacer(minLength: CoordsSpacing.small)
                CopyButton(
                    isConfirmed: model.isCopyConfirmed,
                    accessibilityLabel: model.copyAccessibilityLabel,
                    action: onCopy
                )
            }
            Divider()
            VStack(alignment: .leading, spacing: CoordsSpacing.xxSmall) {
                SecondaryFormatRow(model: model, action: onCycleFormat)
                CoordinateFootnote(model: model)
                if let altitudeText = model.altitudeText {
                    Label(altitudeText, systemImage: "mountain.2")
                        .font(CoordsTypography.caption)
                        .foregroundStyle(CoordsPalette.inkSecondary)
                }
            }
        }
        .glassCard()
        .opacity(model.isRefreshing ? CoordsOpacity.refreshingContent : 1)
        .coordsAnimation(CoordsMotion.dimming, value: model.isRefreshing)
        .accessibilityElement(children: .contain)
    }
}

private struct CoordinateValue: View {
    let label: String
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: CoordsSpacing.xxSmall) {
            SectionLabel(label)
            Text(text)
                .font(CoordsTypography.coordinateValue)
                .foregroundStyle(CoordsPalette.inkPrimary)
                .minimumScaleFactor(CoordsTypography.coordinateMinimumScale)
                .lineLimit(1)
                .contentTransition(.numericText())
                .coordsAnimation(CoordsMotion.valueChange, value: text)
                .textSelection(.enabled)
        }
    }
}

private struct SecondaryFormatRow: View {
    let model: CoordinateCardModel
    let action: @MainActor () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: CoordsSpacing.small) {
                SectionLabel(model.secondaryFormatName)
                    .frame(minWidth: CoordsMetrics.formatLabelMinWidth, alignment: .leading)
                Text(model.secondaryValueText)
                    .font(CoordsTypography.coordinateDetail)
                    .foregroundStyle(CoordsPalette.inkPrimary)
                    .minimumScaleFactor(CoordsTypography.detailMinimumScale)
                    .lineLimit(1)
                    .contentTransition(.interpolate)
                Spacer(minLength: 0)
                Image(systemName: "chevron.up.chevron.down")
                    .font(CoordsTypography.chevron)
                    .foregroundStyle(CoordsPalette.inkSecondary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .coordsAnimation(CoordsMotion.formatSwitch, value: model.secondaryFormatName)
        .sensoryFeedback(.selection, trigger: model.secondaryFormatName)
        .accessibilityLabel(model.secondaryAccessibilityLabel)
        .accessibilityHint("Switches the coordinate format")
    }
}

private struct CoordinateFootnote: View {
    let model: CoordinateCardModel

    var body: some View {
        HStack(spacing: CoordsSpacing.small) {
            if model.isRefreshing {
                ProgressView().controlSize(.mini)
                Text("Updating…")
            } else {
                if let accuracyText = model.accuracyText {
                    Text(accuracyText)
                    Text("·")
                }
                Text("Updated \(model.updatedAt, style: .relative) ago")
            }
        }
        .font(CoordsTypography.caption)
        .foregroundStyle(CoordsPalette.inkSecondary)
    }
}

private struct CopyButton: View {
    let isConfirmed: Bool
    let accessibilityLabel: String
    let action: @MainActor () -> Void

    var body: some View {
        Button(action: action) {
            IconBadge(
                systemImage: isConfirmed ? "checkmark" : "doc.on.doc",
                style: .tinted(CoordsPalette.brand),
                diameter: CoordsMetrics.minimumTouchTarget,
                glyphFont: CoordsTypography.iconButtonGlyph
            )
            .contentTransition(.symbolEffect(.replace))
        }
        .accessibilityLabel(accessibilityLabel)
        .sensoryFeedback(.success, trigger: isConfirmed) { _, isNowConfirmed in isNowConfirmed }
    }
}
