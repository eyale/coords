import CoordsDomain
import CoordsPresentation
import WidgetKit

struct CurrentLocationEntry: TimelineEntry {
    let date: Date
    let model: LocationWidgetModel?
}

struct CurrentLocationProvider: TimelineProvider {
    func placeholder(in context: Context) -> CurrentLocationEntry {
        CurrentLocationEntry(date: .now, model: LocationWidgetModel(coordinate: .widgetSample))
    }

    func getSnapshot(in context: Context, completion: @escaping @Sendable (CurrentLocationEntry) -> Void) {
        let stored = WidgetDIContainer.makeStore().load()
        let coordinate = context.isPreview ? stored ?? .widgetSample : stored
        completion(CurrentLocationEntry(date: .now, model: coordinate.map(LocationWidgetModel.init)))
    }

    func getTimeline(in context: Context, completion: @escaping @Sendable (Timeline<CurrentLocationEntry>) -> Void) {
        Task { @MainActor in
            let coordinate = await WidgetDIContainer.makeRefreshStoredCoordinate().execute()
            let entry = CurrentLocationEntry(date: .now, model: coordinate.map(LocationWidgetModel.init))
            completion(Timeline(entries: [entry], policy: .never))
        }
    }
}

private extension Coordinate {
    static var widgetSample: Coordinate {
        Coordinate(
            latitude: 50.450123,
            longitude: 30.523417,
            horizontalAccuracyMeters: 5,
            timestamp: .now,
            altitudeMeters: 179
        )
    }
}
