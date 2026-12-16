import CoordsDomain
import Foundation

public struct AppleMapsProvider: MapProvider {
    public init() {}

    public let id = "apple"
    public let name = "Apple Maps"

    public func url(for coordinate: Coordinate) -> URL? {
        var components = URLComponents(string: "https://maps.apple.com/")
        let point = "\(coordinate.latitude),\(coordinate.longitude)"
        components?.queryItems = [
            URLQueryItem(name: "ll", value: point),
            URLQueryItem(name: "q", value: point)
        ]
        return components?.url
    }
}

public struct GoogleMapsProvider: MapProvider {
    public init() {}

    public let id = "google"
    public let name = "Google Maps"

    public func url(for coordinate: Coordinate) -> URL? {
        // Universal link: opens the Google Maps app when installed, Safari otherwise.
        var components = URLComponents(string: "https://www.google.com/maps/search/")
        components?.queryItems = [
            URLQueryItem(name: "api", value: "1"),
            URLQueryItem(name: "query", value: "\(coordinate.latitude),\(coordinate.longitude)")
        ]
        return components?.url
    }
}

public struct WazeMapsProvider: MapProvider {
    public init() {}

    public let id = "waze"
    public let name = "Waze"

    public func url(for coordinate: Coordinate) -> URL? {
        var components = URLComponents(string: "https://waze.com/ul")
        components?.queryItems = [
            URLQueryItem(name: "ll", value: "\(coordinate.latitude),\(coordinate.longitude)"),
            URLQueryItem(name: "navigate", value: "yes")
        ]
        return components?.url
    }
}
