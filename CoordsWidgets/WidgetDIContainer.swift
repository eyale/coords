import CoordsData
import CoordsDomain

enum WidgetDIContainer {
    static func makeStore() -> any LastCoordinateStore {
        QualityGuardedCoordinateStore(store: SharedLastCoordinateStore())
    }

    @MainActor
    static func makeRefreshStoredCoordinate() -> any RefreshStoredCoordinateUseCase {
        DefaultRefreshStoredCoordinateUseCase(
            store: makeStore(),
            fetchCurrentLocation: DefaultFetchCurrentLocationUseCase(
                repository: WidgetLocationRepository(repository: CoreLocationRepository())
            )
        )
    }
}
