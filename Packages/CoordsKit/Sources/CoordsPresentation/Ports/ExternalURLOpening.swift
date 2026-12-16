import Foundation

@MainActor
public protocol ExternalURLOpening {
    func open(_ url: URL)
    func openAppSettings()
}
