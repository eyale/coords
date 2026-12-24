import ActivityKit
import CoordsDesign
import CoordsPresentation
import SwiftUI
import WidgetKit

struct LiveCoordinateActivityWidget: Widget {
    var body: some WidgetConfiguration {
        if #available(iOS 18, *) {
            return configuration.supplementalActivityFamilies([.small])
        } else {
            return configuration
        }
    }

    private var configuration: some WidgetConfiguration {
        ActivityConfiguration(for: LiveCoordinateAttributes.self) { context in
            LiveCoordinateView(
                model: CoordinateComplicationModel(coordinate: context.state.coordinate),
                endsAt: context.attributes.endsAt,
                isEnded: context.isStale
            )
            .activityBackgroundTint(CoordsPalette.card)
        } dynamicIsland: { context in
            let model = CoordinateComplicationModel(coordinate: context.state.coordinate)
            return DynamicIsland {
                DynamicIslandExpandedRegion(.center) {
                    LiveCoordinatePair(model: model, font: CoordsTypography.widgetMediumValue)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    LiveCoordinateFooter(model: model, endsAt: context.attributes.endsAt, isEnded: context.isStale)
                }
            } compactLeading: {
                Text(model.shortLatitudeText).font(CoordsTypography.liveCompactValue)
            } compactTrailing: {
                Text(model.shortLongitudeText).font(CoordsTypography.liveCompactValue)
            } minimal: {
                Image(systemName: "location.fill")
            }
            .keylineTint(CoordsPalette.brand)
        }
    }
}
