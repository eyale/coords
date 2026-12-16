import SwiftUI

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

extension Color {
    init(lightHex: UInt32, darkHex: UInt32) {
        #if os(watchOS)
        self.init(uiColor: UIColor(hex: darkHex))
        #elseif canImport(UIKit)
        self.init(uiColor: UIColor { traits in
            UIColor(hex: traits.userInterfaceStyle == .dark ? darkHex : lightHex)
        })
        #elseif canImport(AppKit)
        self.init(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            return NSColor(hex: isDark ? darkHex : lightHex)
        })
        #endif
    }
}

private struct RGBComponents {
    let red: CGFloat
    let green: CGFloat
    let blue: CGFloat

    init(hex: UInt32) {
        let channelMaximum: CGFloat = 255
        red = CGFloat((hex >> 16) & 0xFF) / channelMaximum
        green = CGFloat((hex >> 8) & 0xFF) / channelMaximum
        blue = CGFloat(hex & 0xFF) / channelMaximum
    }
}

#if canImport(UIKit)
private extension UIColor {
    convenience init(hex: UInt32) {
        let rgb = RGBComponents(hex: hex)
        self.init(red: rgb.red, green: rgb.green, blue: rgb.blue, alpha: 1)
    }
}
#elseif canImport(AppKit)
private extension NSColor {
    convenience init(hex: UInt32) {
        let rgb = RGBComponents(hex: hex)
        self.init(srgbRed: rgb.red, green: rgb.green, blue: rgb.blue, alpha: 1)
    }
}
#endif
