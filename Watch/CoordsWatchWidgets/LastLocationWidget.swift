import CoordsData
import CoordsDesign
import CoordsPresentation
import SwiftUI
import WidgetKit

struct LastLocationWidget: Widget {
    private static let kind = "LastLocationWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: Self.kind, provider: LastLocationProvider()) { entry in
            LastLocationWidgetView(model: entry.model)
                .containerBackground(CoordsPalette.nightGradient, for: .widget)
        }
        .configurationDisplayName("Last location")
        .description("Your latest coordinates from Coords.")
        .supportedFamilies([.accessoryRectangular, .accessoryCircular, .accessoryInline, .accessoryCorner])
    }
}

struct LastLocationEntry: TimelineEntry {
    let date: Date
    let model: CoordinateComplicationModel?
}

struct LastLocationProvider: TimelineProvider {
    private let store = SharedLastCoordinateStore()

    func placeholder(in context: Context) -> LastLocationEntry {
        LastLocationEntry(date: .now, model: nil)
    }

    func getSnapshot(in context: Context, completion: @escaping (LastLocationEntry) -> Void) {
        completion(currentEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<LastLocationEntry>) -> Void) {
        completion(Timeline(entries: [currentEntry()], policy: .never))
    }

    private func currentEntry() -> LastLocationEntry {
        LastLocationEntry(date: .now, model: store.load().map(CoordinateComplicationModel.init(coordinate:)))
    }
}
