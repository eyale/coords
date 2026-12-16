#if os(iOS) || os(watchOS)
import CoordsDomain
import CoreLocation
import Foundation

@MainActor
public final class CoreLocationHeadingRepository: NSObject, HeadingRepository {
    private static let minimumHeadingChangeDegrees: CLLocationDegrees = 2

    private let manager = CLLocationManager()
    private var activeContinuation: AsyncStream<Double>.Continuation?
    private var activeStreamID: UUID?

    override public init() {
        super.init()
        manager.delegate = self
        manager.headingFilter = Self.minimumHeadingChangeDegrees
    }

    public func headings() -> AsyncStream<Double> {
        let (stream, continuation) = AsyncStream<Double>.makeStream(bufferingPolicy: .bufferingNewest(1))
        guard CLLocationManager.headingAvailable() else {
            continuation.finish()
            return stream
        }
        let streamID = UUID()
        activeContinuation?.finish()
        activeContinuation = continuation
        activeStreamID = streamID
        continuation.onTermination = { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.stopUpdating(streamID: streamID)
            }
        }
        manager.startUpdatingHeading()
        return stream
    }

    private func stopUpdating(streamID: UUID) {
        guard activeStreamID == streamID else { return }
        manager.stopUpdatingHeading()
        activeContinuation = nil
        activeStreamID = nil
    }
}

extension CoreLocationHeadingRepository: CLLocationManagerDelegate {
    nonisolated public func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        guard newHeading.headingAccuracy >= 0 else { return }
        let degrees = newHeading.trueHeading >= 0 ? newHeading.trueHeading : newHeading.magneticHeading
        MainActor.assumeIsolated {
            _ = activeContinuation?.yield(degrees)
        }
    }
}
#endif
