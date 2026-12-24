import CoordsDomain
import Foundation
import Observation

@MainActor
@Observable
public final class LiveUpdatesSession {
    public static let defaultMaximumDuration = Duration.seconds(60 * 60)
    static let widgetPublishIntervalSeconds: TimeInterval = 5 * 60

    public private(set) var endsAt: Date?

    private let observeLiveLocation: any ObserveLiveLocationUseCase
    private let publisher: any LastCoordinatePublishing
    private let presenter: (any LiveCoordinatePresenting)?
    private let policy: CoordinateQualityPolicy
    private let clock: any Clock<Duration>
    private let maximumDuration: Duration
    private let now: @MainActor () -> Date
    private var latestCoordinate: Coordinate?
    private var publishedCoordinate: Coordinate?
    private var isPresenting = false
    private var updatesTask: Task<Void, Never>?
    private var deadlineTask: Task<Void, Never>?

    public init(
        observeLiveLocation: any ObserveLiveLocationUseCase,
        publisher: any LastCoordinatePublishing,
        presenter: (any LiveCoordinatePresenting)? = nil,
        policy: CoordinateQualityPolicy = CoordinateQualityPolicy(),
        clock: any Clock<Duration> = ContinuousClock(),
        maximumDuration: Duration = LiveUpdatesSession.defaultMaximumDuration,
        now: @escaping @MainActor () -> Date = { Date() }
    ) {
        self.observeLiveLocation = observeLiveLocation
        self.publisher = publisher
        self.presenter = presenter
        self.policy = policy
        self.clock = clock
        self.maximumDuration = maximumDuration
        self.now = now
    }

    public var isActive: Bool { endsAt != nil }

    func start(
        from initialCoordinate: Coordinate?,
        onCoordinate: @escaping @MainActor (Coordinate) -> Void,
        onDenied: @escaping @MainActor () -> Void
    ) {
        guard !isActive else { return }
        endsAt = now().addingTimeInterval(TimeInterval(maximumDuration.components.seconds))
        latestCoordinate = initialCoordinate
        publishedCoordinate = initialCoordinate
        initialCoordinate.map(present)
        observeCoordinates(onCoordinate: onCoordinate, onDenied: onDenied)
        scheduleDeadline()
    }

    public func stop() {
        guard isActive else { return }
        updatesTask?.cancel()
        deadlineTask?.cancel()
        endsAt = nil
        publishLatestIfNeeded()
        presenter?.end()
        isPresenting = false
    }

    private func observeCoordinates(
        onCoordinate: @escaping @MainActor (Coordinate) -> Void,
        onDenied: @escaping @MainActor () -> Void
    ) {
        let coordinates = observeLiveLocation.execute()
        updatesTask = Task { [weak self] in
            do {
                for try await coordinate in coordinates {
                    guard let self, !Task.isCancelled else { return }
                    receive(coordinate, onCoordinate: onCoordinate)
                }
            } catch LocationError.permissionDenied {
                guard !Task.isCancelled else { return }
                onDenied()
            } catch {}
            guard !Task.isCancelled else { return }
            self?.stop()
        }
    }

    private func scheduleDeadline() {
        deadlineTask = Task { [weak self, clock, maximumDuration] in
            do {
                try await clock.sleep(for: maximumDuration)
            } catch {
                return
            }
            guard !Task.isCancelled else { return }
            self?.stop()
        }
    }

    private func receive(_ candidate: Coordinate, onCoordinate: @MainActor (Coordinate) -> Void) {
        guard let endsAt, now() < endsAt else {
            stop()
            return
        }
        let coordinate = policy.preferred(current: latestCoordinate, candidate: candidate)
        guard coordinate != latestCoordinate else { return }
        latestCoordinate = coordinate
        onCoordinate(coordinate)
        present(coordinate)
        publishIfDue(coordinate)
    }

    private func present(_ coordinate: Coordinate) {
        guard let endsAt else { return }
        if isPresenting {
            presenter?.update(coordinate)
        } else {
            presenter?.begin(with: coordinate, endsAt: endsAt)
            isPresenting = true
        }
    }

    private func publishIfDue(_ coordinate: Coordinate) {
        if let publishedCoordinate {
            let elapsed = coordinate.timestamp.timeIntervalSince(publishedCoordinate.timestamp)
            guard elapsed >= Self.widgetPublishIntervalSeconds else { return }
        }
        publish(coordinate)
    }

    private func publishLatestIfNeeded() {
        guard let latestCoordinate, latestCoordinate != publishedCoordinate else { return }
        publish(latestCoordinate)
    }

    private func publish(_ coordinate: Coordinate) {
        publisher.publish(coordinate)
        publishedCoordinate = coordinate
    }
}
