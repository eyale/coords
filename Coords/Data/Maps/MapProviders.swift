import Foundation

struct AppleMapsProvider: MapProvider {
    let id = "apple"
    let name = "Apple Maps"

    func url(for coordinate: Coordinate) -> URL? {
        var components = URLComponents(string: "https://maps.apple.com/")
        let point = "\(coordinate.latitude),\(coordinate.longitude)"
        components?.queryItems = [
            URLQueryItem(name: "ll", value: point),
            URLQueryItem(name: "q", value: point)
        ]
        return components?.url
    }
}

struct GoogleMapsProvider: MapProvider {
    let id = "google"
    let name = "Google Maps"

    func url(for coordinate: Coordinate) -> URL? {
        // Universal link: opens the Google Maps app when installed, Safari otherwise.
        var components = URLComponents(string: "https://www.google.com/maps/search/")
        components?.queryItems = [
            URLQueryItem(name: "api", value: "1"),
            URLQueryItem(name: "query", value: "\(coordinate.latitude),\(coordinate.longitude)")
        ]
        return components?.url
    }
}

struct WazeMapsProvider: MapProvider {
    let id = "waze"
    let name = "Waze"

    func url(for coordinate: Coordinate) -> URL? {
        var components = URLComponents(string: "https://waze.com/ul")
        components?.queryItems = [
            URLQueryItem(name: "ll", value: "\(coordinate.latitude),\(coordinate.longitude)"),
            URLQueryItem(name: "navigate", value: "yes")
        ]
        return components?.url
    }
}
