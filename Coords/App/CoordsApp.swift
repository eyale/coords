import CoordsDesign
import SwiftUI

@main
struct CoordsApp: App {
    private let container = AppDIContainer()

    var body: some Scene {
        WindowGroup {
            GlyphRevealSplash(systemImage: "location.fill") {
                container.makeCoordsScreen()
            }
        }
    }
}
