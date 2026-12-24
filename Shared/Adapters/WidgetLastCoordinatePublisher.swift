import CoordsDomain
import CoordsPresentation
import WidgetKit

struct WidgetLastCoordinatePublisher: LastCoordinatePublishing {
    let store: any LastCoordinateStore

    func publish(_ coordinate: Coordinate) {
        store.save(coordinate)
        WidgetCenter.shared.reloadAllTimelines()
    }
}
