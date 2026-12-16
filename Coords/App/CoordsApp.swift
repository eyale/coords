import SwiftUI

@main
struct CoordsApp: App {
    private let container = AppDIContainer()

    var body: some Scene {
        WindowGroup {
            SplashContainer {
                container.makeCoordsScreen()
            }
        }
    }
}
