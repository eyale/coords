import CoordsDesign
import SwiftUI
import WidgetKit

struct CurrentLocationWidget: Widget {
    private static let kind = "CurrentLocationWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: Self.kind, provider: CurrentLocationProvider()) { entry in
            CurrentLocationWidgetView(model: entry.model)
                .containerBackground(CoordsPalette.widgetBackground, for: .widget)
        }
        .configurationDisplayName("Coordinates")
        .description("Your last known coordinates, with accuracy and time.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
