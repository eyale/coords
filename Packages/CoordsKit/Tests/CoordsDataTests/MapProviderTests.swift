import CoordsData
import CoordsDomain
import Foundation
import Testing

struct MapProviderTests {
    private let point = Coordinate(latitude: 48.85837, longitude: 2.294481, horizontalAccuracyMeters: nil, timestamp: .now)

    @Test func appleMaps() {
        #expect(AppleMapsProvider().url(for: point)?.absoluteString == "https://maps.apple.com/?ll=48.85837,2.294481&q=48.85837,2.294481")
    }

    @Test func googleMaps() {
        #expect(GoogleMapsProvider().url(for: point)?.absoluteString == "https://www.google.com/maps/search/?api=1&query=48.85837,2.294481")
    }

    @Test func waze() {
        #expect(WazeMapsProvider().url(for: point)?.absoluteString == "https://waze.com/ul?ll=48.85837,2.294481&navigate=yes")
    }
}
