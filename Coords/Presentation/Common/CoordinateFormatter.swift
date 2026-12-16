import Foundation

/// Turns a `Coordinate` into the strings the UI shows. Pure, so it is easy to test later.
enum CoordinateFormatter {
    static func decimal(_ value: Double, positive: String, negative: String) -> String {
        let hemisphere = value >= 0 ? positive : negative
        return String(format: "%.6f° %@", abs(value), hemisphere)
    }

    static func latitude(_ coordinate: Coordinate) -> String {
        decimal(coordinate.latitude, positive: "N", negative: "S")
    }

    static func longitude(_ coordinate: Coordinate) -> String {
        decimal(coordinate.longitude, positive: "E", negative: "W")
    }

    static func dms(_ value: Double, positive: String, negative: String) -> String {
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

    static func dms(_ coordinate: Coordinate) -> String {
        dms(coordinate.latitude, positive: "N", negative: "S") + "  " + dms(coordinate.longitude, positive: "E", negative: "W")
    }

    /// Plain signed pair that pastes cleanly into any maps search box.
    static func shareText(_ coordinate: Coordinate) -> String {
        String(format: "%.6f, %.6f", coordinate.latitude, coordinate.longitude)
    }

    static func accuracy(_ coordinate: Coordinate) -> String? {
        guard let meters = coordinate.horizontalAccuracy else { return nil }
        return "± \(Int(meters.rounded())) m"
    }
}
