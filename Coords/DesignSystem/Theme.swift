import SwiftUI

/// Design tokens. Colors live in Assets.xcassets with light and dark variants.
enum Theme {
    enum Colors {
        static let brand = Color("AccentColor")
        static let onBrand = Color("OnBrand")
        static let coral = Color("BrandCoral")
        static let surface = Color("Surface")
        static let card = Color("Card")
        static let inkPrimary = Color("InkPrimary")
        static let inkSecondary = Color("InkSecondary")
    }

    enum Spacing {
        static let xs: CGFloat = 4
        static let s: CGFloat = 8
        static let m: CGFloat = 16
        static let l: CGFloat = 24
        static let xl: CGFloat = 32
    }

    enum Radius {
        static let button: CGFloat = 14
        static let card: CGFloat = 24
    }

    enum Typography {
        static var coordinate: Font { .system(size: 30, weight: .semibold, design: .monospaced) }
        static var label: Font { .system(size: 12, weight: .semibold).width(.expanded) }
        static var detail: Font { .system(size: 15, weight: .regular, design: .monospaced) }
    }
}
