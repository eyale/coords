import ActivityKit
import CoordsDomain
import Foundation

struct LiveCoordinateAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        let coordinate: Coordinate
    }

    let endsAt: Date
}
