import CoordsDomain
import Foundation

/// Turns a `Coordinate` into the strings the UI shows. Pure, so it is easy to test later.
public enum CoordinateFormatter {
    public static func decimal(_ value: Double, positive: String, negative: String) -> String {
        let hemisphere = value >= 0 ? positive : negative
        return String(format: "%.6f° %@", abs(value), hemisphere)
    }

    public static func latitude(_ coordinate: Coordinate) -> String {
        decimal(coordinate.latitude, positive: "N", negative: "S")
    }

    public static func longitude(_ coordinate: Coordinate) -> String {
        decimal(coordinate.longitude, positive: "E", negative: "W")
    }

    public static func dms(_ value: Double, positive: String, negative: String) -> String {
        let hemisphere = value >= 0 ? positive : negative
        let absolute = abs(value)
        var degrees = Int(absolute)
        let minutesFull = (absolute - Double(degrees)) * 60
        var minutes = Int(minutesFull)
        var seconds = ((minutesFull - Double(minutes)) * 60 * 10).rounded() / 10
        if seconds >= 60 { seconds = 0; minutes += 1 }
        if minutes >= 60 { minutes = 0; degrees += 1 }
        return String(format: "%ld°%02ld′%04.1f″ %@", degrees, minutes, seconds, hemisphere)
    }

    public static func dms(_ coordinate: Coordinate) -> String {
        dms(coordinate.latitude, positive: "N", negative: "S") + "  " + dms(coordinate.longitude, positive: "E", negative: "W")
    }

    /// Plain signed pair that pastes cleanly into any maps search box.
    public static func shareText(_ coordinate: Coordinate) -> String {
        String(format: "%.6f, %.6f", coordinate.latitude, coordinate.longitude)
    }

    public static func utm(_ coordinate: Coordinate) -> String {
        guard let utm = UTMConverter.utm(latitude: coordinate.latitude, longitude: coordinate.longitude) else {
            return "Outside UTM range"
        }
        return String(format: "%ld%@ %.0f E %.0f N", utm.zone, String(utm.band), utm.easting.rounded(.down), utm.northing.rounded(.down))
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
        guard let meters = coordinate.altitude else { return nil }
        return "\(Int(meters.rounded())) m above sea level"
    }

    /// "NE 42°"
    public static func heading(_ degrees: Double) -> String {
        let points = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
        let normalized = (degrees.truncatingRemainder(dividingBy: 360) + 360).truncatingRemainder(dividingBy: 360)
        let index = Int((normalized + 22.5) / 45) % 8
        return "\(points[index]) \(Int(normalized.rounded()) % 360)°"
    }

    public static func accuracy(_ coordinate: Coordinate) -> String? {
        guard let meters = coordinate.horizontalAccuracy else { return nil }
        return "± \(Int(meters.rounded())) m"
    }
}
