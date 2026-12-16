import CoordsData
import CoordsDomain
import Foundation
import Testing

struct SharedLastCoordinateStoreTests {
    @Test func savedCoordinateLoadsBack() {
        let suiteName = "SharedLastCoordinateStoreTests.\(UUID().uuidString)"
        let sut = SharedLastCoordinateStore(suiteName: suiteName)
        let point = Coordinate(
            latitude: -22.951916,
            longitude: -43.210487,
            horizontalAccuracyMeters: 8,
            timestamp: Date(timeIntervalSince1970: 1_800_000_000),
            altitudeMeters: 700
        )
        #expect(sut.load() == nil)
        sut.save(point)
        #expect(sut.load() == point)
        UserDefaults().removePersistentDomain(forName: suiteName)
    }
}
