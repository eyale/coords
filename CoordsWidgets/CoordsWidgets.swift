import SwiftUI
import WidgetKit

@main
struct CoordsWidgets: WidgetBundle {
    var body: some Widget {
        CurrentLocationWidget()
        LiveCoordinateActivityWidget()
    }
}
