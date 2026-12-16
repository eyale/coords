import CoordsDomain
import Foundation

public enum CoordinateFormatter {
    private static let minutesPerDegree = 60.0
    private static let secondsPerMinute = 60.0
    private static let secondsPrecision = 10.0
    private static let fullTurnDegrees = 360.0
    private static let compassPoints = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
    private static var compassSectorDegrees: Double { fullTurnDegrees / Double(compassPoints.count) }

    public static func decimal(_ value: Double, positive: String, negative: String) -> String {
        let hemisphere = value >= 0 ? positive : negative
        return String(format: "%.6f° %@", abs(value), hemisphere)
    }

    public static func compactLatitude(_ coordinate: Coordinate) -> String {
        compact(coordinate.latitude, positive: "N", negative: "S")
    }

    public static func compactLongitude(_ coordinate: Coordinate) -> String {
        compact(coordinate.longitude, positive: "E", negative: "W")
    }

    public static func shortPair(_ coordinate: Coordinate) -> String {
        String(format: "%.4f, %.4f", coordinate.latitude, coordinate.longitude)
    }

    public static func latitude(_ coordinate: Coordinate) -> String {
        decimal(coordinate.latitude, positive: "N", negative: "S")
    }

    public static func longitude(_ coordinate: Coordinate) -> String {
        decimal(coordinate.longitude, positive: "E", negative: "W")
    }

    static func compact(_ value: Double, positive: String, negative: String) -> String {
        let hemisphere = value >= 0 ? positive : negative
        return String(format: "%.4f° %@", abs(value), hemisphere)
    }

    public static func dms(_ value: Double, positive: String, negative: String) -> String {
        let hemisphere = value >= 0 ? positive : negative
        let absolute = abs(value)
        var degrees = Int(absolute)
        let totalMinutes = (absolute - Double(degrees)) * minutesPerDegree
        var minutes = Int(totalMinutes)
        var seconds = ((totalMinutes - Double(minutes)) * secondsPerMinute * secondsPrecision).rounded() / secondsPrecision
        if seconds >= secondsPerMinute {
            seconds = 0
            minutes += 1
        }
        if Double(minutes) >= minutesPerDegree {
            minutes = 0
            degrees += 1
        }
        return String(format: "%ld°%02ld′%04.1f″ %@", degrees, minutes, seconds, hemisphere)
    }

    public static func dms(_ coordinate: Coordinate) -> String {
        dms(coordinate.latitude, positive: "N", negative: "S") + "  " + dms(coordinate.longitude, positive: "E", negative: "W")
    }

    public static func shareText(_ coordinate: Coordinate) -> String {
        String(format: "%.6f, %.6f", coordinate.latitude, coordinate.longitude)
    }

    public static func utm(_ coordinate: Coordinate) -> String {
        guard let utm = UTMConverter.utm(latitude: coordinate.latitude, longitude: coordinate.longitude) else {
            return "Outside UTM range"
        }
        return String(
            format: "%ld%@ %.0f E %.0f N",
            utm.zone,
            String(utm.band),
            utm.easting.rounded(.down),
            utm.northing.rounded(.down)
        )
    }

    public static func mgrs(_ coordinate: Coordinate) -> String {
        UTMConverter.mgrs(latitude: coordinate.latitude, longitude: coordinate.longitude) ?? "Outside MGRS range"
    }

    public static func string(_ coordinate: Coordinate, format: CoordinateFormat) -> String {
        switch format {
        case .dms: dms(coordinate)
        case .utm: utm(coordinate)
        case .mgrs: mgrs(coordinate)
        }
    }

    public static func altitude(_ coordinate: Coordinate) -> String? {
        guard let meters = coordinate.altitudeMeters else { return nil }
        return "\(Int(meters.rounded())) m above sea level"
    }

    public static func heading(_ degrees: Double) -> String {
        let normalized = normalizedDegrees(degrees)
        let sector = Int((normalized + compassSectorDegrees / 2) / compassSectorDegrees) % compassPoints.count
        let wholeDegrees = Int(normalized.rounded()) % Int(fullTurnDegrees)
        return "\(compassPoints[sector]) \(wholeDegrees)°"
    }

    public static func accuracy(_ coordinate: Coordinate) -> String? {
        guard let meters = coordinate.horizontalAccuracyMeters else { return nil }
        return "± \(Int(meters.rounded())) m"
    }

    static func normalizedDegrees(_ degrees: Double) -> Double {
        let remainder = degrees.truncatingRemainder(dividingBy: fullTurnDegrees)
        return remainder < 0 ? remainder + fullTurnDegrees : remainder
    }
}
