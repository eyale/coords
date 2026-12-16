import SwiftUI

@main
struct CoordsWatchApp: App {
    private let container = WatchDIContainer()

    var body: some Scene {
        WindowGroup {
            container.makeCoordsScreen()
        }
    }
}
