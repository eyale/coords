import CoordsDomain
import CoordsPresentation
import Foundation
import Testing

struct CoordinateFormatterTests {
    private let eiffel = Coordinate(latitude: 48.858370, longitude: 2.294481, horizontalAccuracy: 4.6, timestamp: .now)
    private let rio = Coordinate(latitude: -22.951916, longitude: -43.210487, horizontalAccuracy: nil, timestamp: .now)

    @Test func decimalAddsHemisphere() {
        #expect(CoordinateFormatter.latitude(eiffel) == "48.858370° N")
        #expect(CoordinateFormatter.longitude(eiffel) == "2.294481° E")
        #expect(CoordinateFormatter.latitude(rio) == "22.951916° S")
        #expect(CoordinateFormatter.longitude(rio) == "43.210487° W")
    }

    @Test func dmsFormat() {
        #expect(CoordinateFormatter.dms(eiffel) == "48°51′30.1″ N  2°17′40.1″ E")
    }

    @Test func dmsCarriesRoundedSeconds() {
        // 0.9999999° rounds to 60.0″, which must carry into the minutes and degrees.
        #expect(CoordinateFormatter.dms(0.9999999, positive: "N", negative: "S") == "1°00′00.0″ N")
    }

    @Test func shareTextIsSignedPair() {
        #expect(CoordinateFormatter.shareText(rio) == "-22.951916, -43.210487")
    }

    @Test func accuracy() {
        #expect(CoordinateFormatter.accuracy(eiffel) == "± 5 m")
        #expect(CoordinateFormatter.accuracy(rio) == nil)
    }
}

struct CoordinateFormatterExtrasTests {
    @Test(arguments: [(0.0, "N 0°"), (42.4, "NE 42°"), (359.6, "N 0°"), (-90.0, "W 270°"), (200.0, "S 200°")])
    func heading(degrees: Double, expected: String) {
        #expect(CoordinateFormatter.heading(degrees) == expected)
    }

    @Test func altitude() {
        let point = Coordinate(latitude: 0, longitude: 0, horizontalAccuracy: nil, timestamp: .now, altitude: 35.4)
        #expect(CoordinateFormatter.altitude(point) == "35 m above sea level")
    }

    @Test func formatsCycle() {
        #expect(CoordinateFormat.dms.next == .utm)
        #expect(CoordinateFormat.utm.next == .mgrs)
        #expect(CoordinateFormat.mgrs.next == .dms)
    }
}
