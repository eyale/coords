import SwiftUI

public struct CoordsShadow: Sendable {
    public let color: Color
    public let radius: CGFloat
    public let offsetY: CGFloat

    public init(color: Color, radius: CGFloat, offsetY: CGFloat) {
        self.color = color
        self.radius = radius
        self.offsetY = offsetY
    }
}

public enum CoordsElevation {
    public static let primaryButton = CoordsShadow(color: CoordsPalette.brand.opacity(0.16), radius: 8, offsetY: 4)
    public static let primaryButtonPressed = CoordsShadow(color: CoordsPalette.brand.opacity(0.08), radius: 3, offsetY: 1)
    public static let secondaryButton = CoordsShadow(color: CoordsPalette.shadow.opacity(0.06), radius: 6, offsetY: 3)
    public static let secondaryButtonPressed = CoordsShadow(color: CoordsPalette.shadow.opacity(0.03), radius: 2, offsetY: 1)
    public static let card = CoordsShadow(color: CoordsPalette.brand.opacity(0.08), radius: 20, offsetY: 10)
    public static let badge = CoordsShadow(color: CoordsPalette.shadow.opacity(0.05), radius: 6, offsetY: 3)
    public static let glyph = CoordsShadow(color: CoordsPalette.brand.opacity(0.25), radius: 12, offsetY: 6)
}

public extension View {
    func coordsShadow(_ shadow: CoordsShadow) -> some View {
        self.shadow(color: shadow.color, radius: shadow.radius, y: shadow.offsetY)
    }
}
