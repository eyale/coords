import Foundation

public enum UTMConverter {
    public struct UTM: Equatable, Sendable {
        public let zone: Int
        public let band: Character
        public let easting: Double
        public let northing: Double
        public var isNorthern: Bool { band >= "N" }
    }

    private static let semiMajorAxis = 6_378_137.0
    private static let flattening = 1 / 298.257_223_563
    private static let scaleFactor = 0.9996
    private static let falseEasting = 500_000.0
    private static let falseNorthingSouth = 10_000_000.0
    private static let gridSquareMeters = 100_000.0
    private static let latitudeBands = Array("CDEFGHJKLMNPQRSTUVWX")
    private static let latitudeBandHeightDegrees = 8.0
    private static let southernLimit = 80.0

    public static func utm(latitude: Double, longitude: Double) -> UTM? {
        let validLatitudes = -southernLimit...svalbardLatitudes.upperBound
        guard validLatitudes.contains(latitude), (-180.0...180.0).contains(longitude) else { return nil }

        let zone = zoneNumber(latitude: latitude, longitude: longitude)
        let bandIndex = min(Int((latitude + southernLimit) / latitudeBandHeightDegrees), latitudeBands.count - 1)

        let e2 = flattening * (2 - flattening)
        let e4 = e2 * e2
        let e6 = e4 * e2
        let ep2 = e2 / (1 - e2)

        let phi = latitude * .pi / 180
        let lambda = longitude * .pi / 180
        let lambda0 = Double((zone - 1) * 6 - 180 + 3) * .pi / 180

        let sinPhi = sin(phi)
        let cosPhi = cos(phi)
        let tanPhi = tan(phi)

        let n = semiMajorAxis / sqrt(1 - e2 * sinPhi * sinPhi)
        let t = tanPhi * tanPhi
        let c = ep2 * cosPhi * cosPhi
        let aa = cosPhi * (lambda - lambda0)

        let m1 = (1 - e2 / 4 - 3 * e4 / 64 - 5 * e6 / 256) * phi
        let m2 = (3 * e2 / 8 + 3 * e4 / 32 + 45 * e6 / 1024) * sin(2 * phi)
        let m3 = (15 * e4 / 256 + 45 * e6 / 1024) * sin(4 * phi)
        let m4 = (35 * e6 / 3072) * sin(6 * phi)
        let m = semiMajorAxis * (m1 - m2 + m3 - m4)

        let a3 = aa * aa * aa
        let a5 = a3 * aa * aa
        let eastingSeries = aa + (1 - t + c) * a3 / 6 + (5 - 18 * t + t * t + 72 * c - 58 * ep2) * a5 / 120
        let easting = scaleFactor * n * eastingSeries + falseEasting

        let a2 = aa * aa
        let a4 = a2 * a2
        let a6 = a4 * a2
        var northing = scaleFactor * (m + n * tanPhi * (a2 / 2
            + (5 - t + 9 * c + 4 * c * c) * a4 / 24
            + (61 - 58 * t + t * t + 600 * c - 330 * ep2) * a6 / 720))
        if latitude < 0 { northing += falseNorthingSouth }

        return UTM(zone: zone, band: latitudeBands[bandIndex], easting: easting, northing: northing)
    }

    public static func mgrs(latitude: Double, longitude: Double) -> String? {
        guard let utm = utm(latitude: latitude, longitude: longitude) else { return nil }

        let setCount = 6
        let evenSetRowOffset = 5
        let set = utm.zone % setCount == 0 ? setCount : utm.zone % setCount
        let columnLetters: [Character]
        switch set {
        case 1, 4: columnLetters = Array("ABCDEFGH")
        case 2, 5: columnLetters = Array("JKLMNPQR")
        default: columnLetters = Array("STUVWXYZ")
        }
        let rowLetters = Array("ABCDEFGHJKLMNPQRSTUV")

        let column = Int(utm.easting / gridSquareMeters) - 1
        guard columnLetters.indices.contains(column) else { return nil }
        var row = Int(utm.northing / gridSquareMeters) % rowLetters.count
        if set.isMultiple(of: 2) { row = (row + evenSetRowOffset) % rowLetters.count }

        let east = Int(utm.easting) % Int(gridSquareMeters)
        let north = Int(utm.northing) % Int(gridSquareMeters)
        return String(format: "%ld%@ %@%@ %05ld %05ld",
                      utm.zone, String(utm.band),
                      String(columnLetters[column]), String(rowLetters[row]),
                      east, north)
    }

    private static let norwayLatitudes = 56.0..<64.0
    private static let norwayLongitudes = 3.0..<12.0
    private static let norwayZone = 32
    private static let svalbardLatitudes = 72.0...84.0
    private static let svalbardZonesByLongitude: [(longitudes: Range<Double>, zone: Int)] = [
        (0.0..<9.0, 31), (9.0..<21.0, 33), (21.0..<33.0, 35), (33.0..<42.0, 37)
    ]
    private static let zoneWidthDegrees = 6.0
    private static let lastZone = 60

    private static func zoneNumber(latitude: Double, longitude: Double) -> Int {
        if norwayLatitudes.contains(latitude), norwayLongitudes.contains(longitude) {
            return norwayZone
        }
        if svalbardLatitudes.contains(latitude),
           let svalbard = svalbardZonesByLongitude.first(where: { $0.longitudes.contains(longitude) }) {
            return svalbard.zone
        }
        return min(Int((longitude + 180) / zoneWidthDegrees) + 1, lastZone)
    }
}
