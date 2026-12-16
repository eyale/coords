import CoordsData
import CoordsDomain
import CoordsPresentation
import SwiftUI

@MainActor
final class AppDIContainer {
    private lazy var locationRepository: any LocationRepository = CoreLocationRepository()
    private lazy var headingRepository: any HeadingRepository = CoreLocationHeadingRepository()

    private let mapProviders: [any MapProvider] = [
        AppleMapsProvider(),
        GoogleMapsProvider(),
        WazeMapsProvider()
    ]

    func makeCoordsScreen() -> some View {
        CoordsView(viewModel: makeCoordsViewModel())
    }

    private func makeCoordsViewModel() -> CoordsViewModel {
        CoordsViewModel(
            fetchCurrentLocation: DefaultFetchCurrentLocationUseCase(repository: locationRepository),
            observeHeading: DefaultObserveHeadingUseCase(repository: headingRepository),
            mapProviders: mapProviders,
            clipboard: SystemClipboard(),
            urlOpener: SystemURLOpener()
        )
    }
}
