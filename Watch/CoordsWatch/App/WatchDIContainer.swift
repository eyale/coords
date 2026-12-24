import CoordsData
import CoordsDomain
import CoordsPresentation
import SwiftUI

@MainActor
final class WatchDIContainer {
    private lazy var locationRepository: any LocationRepository = CoreLocationRepository()
    private lazy var headingRepository: any HeadingRepository = CoreLocationHeadingRepository()

    private let lastCoordinatePublisher = WidgetLastCoordinatePublisher(
        store: QualityGuardedCoordinateStore(store: SharedLastCoordinateStore())
    )

    func makeCoordsScreen() -> some View {
        WatchCoordsView(viewModel: makeViewModel())
    }

    private func makeViewModel() -> WatchCoordsViewModel {
        WatchCoordsViewModel(
            fetchCurrentLocation: DefaultFetchCurrentLocationUseCase(repository: locationRepository),
            observeHeading: DefaultObserveHeadingUseCase(repository: headingRepository),
            lastCoordinatePublisher: lastCoordinatePublisher,
            liveSession: LiveUpdatesSession(
                observeLiveLocation: DefaultObserveLiveLocationUseCase(repository: CoreLocationLiveRepository()),
                publisher: lastCoordinatePublisher
            )
        )
    }
}
