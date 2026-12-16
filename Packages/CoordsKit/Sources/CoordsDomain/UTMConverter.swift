import Foundation

/// Universal Transverse Mercator and MGRS grid references on the WGS84 ellipsoid.
/// Pure math, no frameworks. Valid between 80°S and 84°N (polar UPS is not supported).
public enum UTMConverter {
    public struct UTM: Equatable, Sendable {
        public let zone: Int
        public let band: Character
        public let easting: Double
        public let northing: Double
        public var isNorthern: Bool { band >= "N" }
    }

    private static let a = 6_378_137.0
    private static let f = 1 / 298.257_223_563
    private static let k0 = 0.9996
    private static let bands = Array("CDEFGHJKLMNPQRSTUVWX")

    public static func utm(latitude: Double, longitude: Double) -> UTM? {
        guard (-80.0...84.0).contains(latitude), (-180.0...180.0).contains(longitude) else { return nil }

        let zone = zoneNumber(latitude: latitude, longitude: longitude)
        let bandIndex = min(Int((latitude + 80) / 8), bands.count - 1)

        let e2 = f * (2 - f)
        let e4 = e2 * e2
        let e6 = e4 * e2
        let ep2 = e2 / (1 - e2)

        let phi = latitude * .pi / 180
        let lambda = longitude * .pi / 180
        let lambda0 = Double((zone - 1) * 6 - 180 + 3) * .pi / 180

        let sinPhi = sin(phi)
        let cosPhi = cos(phi)
        let tanPhi = tan(phi)

        let n = a / sqrt(1 - e2 * sinPhi * sinPhi)
        let t = tanPhi * tanPhi
        let c = ep2 * cosPhi * cosPhi
        let aa = cosPhi * (lambda - lambda0)

        let m1 = (1 - e2 / 4 - 3 * e4 / 64 - 5 * e6 / 256) * phi
        let m2 = (3 * e2 / 8 + 3 * e4 / 32 + 45 * e6 / 1024) * sin(2 * phi)
        let m3 = (15 * e4 / 256 + 45 * e6 / 1024) * sin(4 * phi)
        let m4 = (35 * e6 / 3072) * sin(6 * phi)
        let m = a * (m1 - m2 + m3 - m4)

        let a3 = aa * aa * aa
        let a5 = a3 * aa * aa
        let easting = k0 * n * (aa + (1 - t + c) * a3 / 6 + (5 - 18 * t + t * t + 72 * c - 58 * ep2) * a5 / 120) + 500_000

        let a2 = aa * aa
        let a4 = a2 * a2
        let a6 = a4 * a2
        var northing = k0 * (m + n * tanPhi * (a2 / 2
            + (5 - t + 9 * c + 4 * c * c) * a4 / 24
            + (61 - 58 * t + t * t + 600 * c - 330 * ep2) * a6 / 720))
        if latitude < 0 { northing += 10_000_000 }

        return UTM(zone: zone, band: bands[bandIndex], easting: easting, northing: northing)
    }

    /// Military Grid Reference System, 1 m precision, e.g. "31U DQ 48250 11951".
    public static func mgrs(latitude: Double, longitude: Double) -> String? {
        guard let utm = utm(latitude: latitude, longitude: longitude) else { return nil }

        let set = utm.zone % 6 == 0 ? 6 : utm.zone % 6
        let columnLetters: [Character]
        switch set {
        case 1, 4: columnLetters = Array("ABCDEFGH")
        case 2, 5: columnLetters = Array("JKLMNPQR")
        default: columnLetters = Array("STUVWXYZ")
        }
        let rowLetters = Array("ABCDEFGHJKLMNPQRSTUV")

        let column = Int(utm.easting / 100_000) - 1
        guard columnLetters.indices.contains(column) else { return nil }
        var row = Int(utm.northing / 100_000) % 20
        if set % 2 == 0 { row = (row + 5) % 20 }

        let east = Int(utm.easting) % 100_000
        let north = Int(utm.northing) % 100_000
        return String(format: "%ld%@ %@%@ %05ld %05ld",
                      utm.zone, String(utm.band),
                      String(columnLetters[column]), String(rowLetters[row]),
                      east, north)
    }

    private static func zoneNumber(latitude: Double, longitude: Double) -> Int {
        // Norway
        if (56.0..<64.0).contains(latitude), (3.0..<12.0).contains(longitude) { return 32 }
        // Svalbard
        if (72.0...84.0).contains(latitude) {
            switch longitude {
            case 0.0..<9.0: return 31
            case 9.0..<21.0: return 33
            case 21.0..<33.0: return 35
            case 33.0..<42.0: return 37
            default: break
            }
        }
        return min(Int((longitude + 180) / 6) + 1, 60)
    }
}
