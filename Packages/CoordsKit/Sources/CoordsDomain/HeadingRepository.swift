import Foundation

@MainActor
public protocol HeadingRepository: AnyObject, Sendable {
    func headings() -> AsyncStream<Double>
}
