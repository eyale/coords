import SwiftUI

public enum CoordsPalette {
    public static let brand = Color(lightHex: 0x10455C, darkHex: 0x5FB3C9)
    public static let brandGradientStart = Color(lightHex: 0x1F6F86, darkHex: 0x8FD3E2)
    public static let accent = Color(lightHex: 0xB84F4E, darkHex: 0xE08B8A)
    public static let surface = Color(lightHex: 0xF4F1EC, darkHex: 0x0B1A21)
    public static let card = Color(lightHex: 0xFFFFFF, darkHex: 0x132A34)
    public static let inkPrimary = Color(lightHex: 0x0B1F28, darkHex: 0xF2F4F5)
    public static let inkSecondary = Color(lightHex: 0x4F5F66, darkHex: 0x9FB2BA)
    public static let onBrand = Color(lightHex: 0xFFFFFF, darkHex: 0x0B1A21)
    public static let liveIndicator = Color(lightHex: 0x1F6F86, darkHex: 0x2F8CA6)
    public static let highlight = Color.white
    public static let shadow = Color.black

    public static var brandGradient: LinearGradient {
        LinearGradient(colors: [brandGradientStart, brand], startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    public static var widgetBackground: LinearGradient {
        LinearGradient(colors: [card, surface], startPoint: .top, endPoint: .bottom)
    }

    public static var nightGradient: LinearGradient {
        LinearGradient(
            colors: [Color(lightHex: 0x1F6F86, darkHex: 0x1F6F86), Color(lightHex: 0x0B1A21, darkHex: 0x0B1A21)],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    public static let backgroundMesh: [Color] = [
        Color(lightHex: 0xF4F1EC, darkHex: 0x0B1A21),
        Color(lightHex: 0xE3EEF0, darkHex: 0x0F2C3A),
        Color(lightHex: 0xF6EDE8, darkHex: 0x0B1A21),
        Color(lightHex: 0xDCEBEF, darkHex: 0x123544),
        Color(lightHex: 0xF8E4E0, darkHex: 0x2A2430),
        Color(lightHex: 0xE6F0F1, darkHex: 0x0E2733),
        Color(lightHex: 0xF4F1EC, darkHex: 0x0B1A21),
        Color(lightHex: 0xF3E9E4, darkHex: 0x103140),
        Color(lightHex: 0xEAF1F1, darkHex: 0x0B1A21)
    ]
}
