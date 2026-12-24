import CoordsData
import CoordsDomain
import CoordsPresentation
import SwiftUI

@MainActor
final class AppDIContainer {
    private lazy var locationRepository: any LocationRepository = CoreLocationRepository()
    private lazy var headingRepository: any HeadingRepository = CoreLocationHeadingRepository()

    private lazy var liveSession = LiveUpdatesSession(
        observeLiveLocation: DefaultObserveLiveLocationUseCase(repository: CoreLocationLiveRepository()),
        publisher: lastCoordinatePublisher,
        presenter: LiveActivityPresenter()
    )
    private let lastCoordinatePublisher = WidgetLastCoordinatePublisher(
        store: QualityGuardedCoordinateStore(store: SharedLastCoordinateStore())
    )

    private let mapProviders: [any MapProvider] = [
        AppleMapsProvider(),
        GoogleMapsProvider(),
        WazeMapsProvider()
    ]

    init() {
        let liveSession = liveSession
        LiveUpdatesStopRelay.onStopRequested = { liveSession.stop() }
    }

    func makeCoordsScreen() -> some View {
        CoordsView(viewModel: makeCoordsViewModel())
    }

    private func makeCoordsViewModel() -> CoordsViewModel {
        CoordsViewModel(
            fetchCurrentLocation: DefaultFetchCurrentLocationUseCase(repository: locationRepository),
            observeHeading: DefaultObserveHeadingUseCase(repository: headingRepository),
            lastCoordinatePublisher: lastCoordinatePublisher,
            liveSession: liveSession,
            mapProviders: mapProviders,
            clipboard: SystemClipboard(),
            urlOpener: SystemURLOpener()
        )
    }
}
