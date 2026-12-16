import SwiftUI

private struct EntranceTransition: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isVisible = false
    let order: Int

    func body(content: Content) -> some View {
        content
            .offset(y: isVisible || reduceMotion ? 0 : CoordsMotion.entranceOffset * CGFloat(order + 1))
            .opacity(isVisible || reduceMotion ? 1 : 0)
            .onAppear {
                let stagger = CoordsMotion.entranceStagger * Double(order)
                withAnimation(CoordsMotion.entrance.delay(stagger)) { isVisible = true }
            }
    }
}

public extension View {
    func entranceTransition(order: Int = 0) -> some View {
        modifier(EntranceTransition(order: order))
    }
}
