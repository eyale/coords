import CoordsDomain
import Foundation
import Testing

struct UTMConverterTests {
    struct Case: Sendable {
        let latitude: Double
        let longitude: Double
        let zone: Int
        let band: Character
        let easting: Double
        let northing: Double
        let mgrs: String
    }

    // Reference values from pyproj (UTM) and the `mgrs` library.
    static let cases: [Case] = [
        Case(
            latitude: 48.858370, longitude: 2.294481, zone: 31, band: "U",
            easting: 448_250.6, northing: 5_411_951.6, mgrs: "31U DQ 48250 11951"
        ),
        Case(
            latitude: -22.951916, longitude: -43.210487, zone: 23, band: "K",
            easting: 683_477.8, northing: 7_460_685.5, mgrs: "23K PQ 83477 60685"
        ),
        Case(
            latitude: 60.0, longitude: 5.5, zone: 32, band: "V",
            easting: 304_838.8, northing: 6_656_575.9, mgrs: "32V LM 04838 56575"
        ),
        Case(
            latitude: 50.4501, longitude: 30.5234, zone: 36, band: "U",
            easting: 324_182.2, northing: 5_591_607.6, mgrs: "36U UA 24182 91607"
        )
    ]

    @Test(arguments: cases)
    func utm(_ item: Case) throws {
        let utm = try #require(UTMConverter.utm(latitude: item.latitude, longitude: item.longitude))
        #expect(utm.zone == item.zone)
        #expect(utm.band == item.band)
        #expect(abs(utm.easting - item.easting) < 0.5)
        #expect(abs(utm.northing - item.northing) < 0.5)
    }

    @Test(arguments: cases)
    func mgrs(_ item: Case) {
        #expect(UTMConverter.mgrs(latitude: item.latitude, longitude: item.longitude) == item.mgrs)
    }

    @Test func polarIsOutOfRange() {
        #expect(UTMConverter.utm(latitude: 85, longitude: 0) == nil)
        #expect(UTMConverter.mgrs(latitude: -81, longitude: 0) == nil)
    }
}
