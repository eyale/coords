#if os(iOS)
import CoordsDomain
import CoreLocation

@MainActor
public final class WidgetLocationRepository: LocationRepository {
    private let manager = CLLocationManager()
    private let repository: any LocationRepository

    public init(repository: any LocationRepository) {
        self.repository = repository
    }

    public func currentLocation() async throws -> Coordinate {
        guard manager.isAuthorizedForWidgetUpdates else { throw LocationError.permissionDenied }
        return try await repository.currentLocation()
    }
}
#endif
