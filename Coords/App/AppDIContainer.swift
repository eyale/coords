import CoordsData
import CoordsDomain
import CoordsPresentation
import SwiftUI

/// Composition root. The only place that knows concrete types from every layer.
@MainActor
final class AppDIContainer {
    // MARK: Data
    private lazy var locationRepository: any LocationRepository = CoreLocationRepository()
    private lazy var headingRepository: any HeadingRepository = CoreLocationHeadingRepository()

    private let mapProviders: [any MapProvider] = [
        AppleMapsProvider(),
        GoogleMapsProvider(),
        WazeMapsProvider()
    ]

    // MARK: Domain
    private func makeFetchCurrentLocationUseCase() -> any FetchCurrentLocationUseCase {
        DefaultFetchCurrentLocationUseCase(repository: locationRepository)
    }

    // MARK: Presentation
    func makeCoordsViewModel() -> CoordsViewModel {
        CoordsViewModel(
            fetchCurrentLocation: makeFetchCurrentLocationUseCase(),
            observeHeading: DefaultObserveHeadingUseCase(repository: headingRepository),
            mapProviders: mapProviders
        )
    }

    func makeCoordsScreen() -> some View {
        CoordsView(viewModel: makeCoordsViewModel())
    }
}
