import Foundation

@MainActor
public protocol HeadingRepository: AnyObject {
    /// Compass heading in degrees (0 = north, clockwise). Finishes at once on devices without a compass.
    func headings() -> AsyncStream<Double>
}
