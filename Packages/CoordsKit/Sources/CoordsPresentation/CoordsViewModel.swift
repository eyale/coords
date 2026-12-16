import CoordsDomain
import Foundation
import Observation

@MainActor
@Observable
public final class CoordsViewModel {
    public typealias State = CoordinateTracker.State

    public static let defaultCopyConfirmationDuration: Duration = .seconds(1.5)

    public private(set) var secondaryFormat: CoordinateFormat = .dms
    public private(set) var isCopyConfirmed = false
    public private(set) var refreshRequestCount = 0
    public var isMapPickerPresented = false

    private let tracker: CoordinateTracker
    private let mapProviders: [any MapProvider]
    private let clipboard: any ClipboardWriting
    private let urlOpener: any ExternalURLOpening
    private let clock: any Clock<Duration>
    private let copyConfirmationDuration: Duration
    private var copyConfirmationResetTask: Task<Void, Never>?

    public init(
        fetchCurrentLocation: any FetchCurrentLocationUseCase,
        observeHeading: (any ObserveHeadingUseCase)? = nil,
        mapProviders: [any MapProvider],
        clipboard: any ClipboardWriting,
        urlOpener: any ExternalURLOpening,
        clock: any Clock<Duration> = ContinuousClock(),
        copyConfirmationDuration: Duration = CoordsViewModel.defaultCopyConfirmationDuration
    ) {
        tracker = CoordinateTracker(fetchCurrentLocation: fetchCurrentLocation, observeHeading: observeHeading)
        self.mapProviders = mapProviders
        self.clipboard = clipboard
        self.urlOpener = urlOpener
        self.clock = clock
        self.copyConfirmationDuration = copyConfirmationDuration
    }

    public var state: State { tracker.state }
    public var lastCoordinate: Coordinate? { tracker.lastCoordinate }
    public var headingBadge: HeadingBadgeModel? { tracker.headingBadge }
    public var isLoading: Bool { tracker.isLoading }

    public var mapOptions: [MapOption] {
        mapProviders.map { MapOption(id: $0.id, name: $0.name) }
    }

    public var shareText: String? {
        lastCoordinate.map(CoordinateFormatter.shareText)
    }

    public var content: CoordsScreenContent {
        switch state {
        case .idle:
            .blank
        case .loading, .loaded:
            lastCoordinate.map { .coordinates(makeCardModel(for: $0)) } ?? .locating
        case .denied:
            .status(.locationDenied)
        case .failed:
            .status(.locationFailed)
        }
    }

    public func onAppear() async {
        await tracker.onAppear()
    }

    public func trackHeading() async {
        await tracker.trackHeading()
    }

    public func locate() async {
        await tracker.locate()
    }

    public func refresh() {
        refreshRequestCount += 1
        tracker.startLocating()
    }

    public func sceneDidBecomeActive() {
        tracker.retryIfInterrupted()
    }

    public func performStatusAction() {
        switch state {
        case .denied:
            urlOpener.openAppSettings()
        case .failed:
            tracker.startLocating()
        case .idle, .loading, .loaded:
            return
        }
    }

    public func cycleFormat() {
        secondaryFormat = secondaryFormat.next
    }

    public func presentMapPicker() {
        isMapPickerPresented = true
    }

    public func openMap(_ option: MapOption) {
        guard
            let lastCoordinate,
            let provider = mapProviders.first(where: { $0.id == option.id }),
            let url = provider.url(for: lastCoordinate)
        else { return }
        urlOpener.open(url)
    }

    public func copyCoordinates() {
        guard let shareText else { return }
        clipboard.write(shareText)
        isCopyConfirmed = true
        scheduleCopyConfirmationReset()
    }

    private func scheduleCopyConfirmationReset() {
        copyConfirmationResetTask?.cancel()
        copyConfirmationResetTask = Task { [weak self, clock, copyConfirmationDuration] in
            do {
                try await clock.sleep(for: copyConfirmationDuration)
            } catch {
                return
            }
            self?.isCopyConfirmed = false
        }
    }

    private func makeCardModel(for coordinate: Coordinate) -> CoordinateCardModel {
        CoordinateCardModel(
            coordinate: coordinate,
            secondaryFormat: secondaryFormat,
            isRefreshing: isLoading,
            isCopyConfirmed: isCopyConfirmed
        )
    }
}
