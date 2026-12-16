import CoordsPresentation
import UIKit

struct SystemURLOpener: ExternalURLOpening {
    func open(_ url: URL) {
        UIApplication.shared.open(url)
    }

    func openAppSettings() {
        guard let settingsURL = URL(string: UIApplication.openSettingsURLString) else { return }
        open(settingsURL)
    }
}
