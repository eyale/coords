import SwiftUI

public enum CoordsTypography {
    public static var screenTitle: Font { Font.largeTitle.bold() }
    public static var screenSubtitle: Font { Font.subheadline }
    public static var coordinateValue: Font { Font.system(size: 30, weight: .semibold, design: .monospaced) }
    public static var coordinateDetail: Font { Font.system(size: 15, weight: .regular, design: .monospaced) }
    public static var sectionLabel: Font { Font.system(size: 12, weight: .semibold).width(.expanded) }
    public static var button: Font { Font.headline }
    public static var caption: Font { Font.footnote }
    public static var chevron: Font { Font.caption.weight(.semibold) }
    public static var badgeValue: Font { Font.subheadline.monospacedDigit().weight(.semibold) }
    public static var messageTitle: Font { Font.title2.bold() }
    public static var messageBody: Font { Font.body }
    public static var statusText: Font { Font.headline }
    public static var iconButtonGlyph: Font { Font.body.weight(.semibold) }
    public static var badgeGlyph: Font { Font.system(size: 14, weight: .semibold) }
    public static var statusGlyph: Font { Font.system(size: 32, weight: .semibold) }
    public static var splashGlyph: Font { Font.system(size: 72, weight: .semibold) }

    public static var compactCoordinateValue: Font { Font.system(.title3, design: .monospaced).weight(.semibold) }
    public static var compactCoordinateDetail: Font { Font.system(.footnote, design: .monospaced) }
    public static var complicationValue: Font { Font.system(.body, design: .monospaced).weight(.semibold) }

    public static var complicationCircularValue: Font { Font.system(.caption2, design: .monospaced).weight(.semibold) }

    public static var widgetTitle: Font { Font.caption.weight(.semibold) }
    public static var widgetFootnote: Font { Font.caption2 }
    public static var widgetSmallValue: Font { Font.system(.body, design: .monospaced).weight(.semibold) }
    public static var widgetMediumValue: Font { Font.system(.title2, design: .monospaced).weight(.semibold) }
    public static var widgetLargeValue: Font { Font.system(.title, design: .monospaced).weight(.semibold) }
    public static var liveCompactValue: Font { Font.caption2.monospacedDigit().weight(.semibold) }

    public static let coordinateMinimumScale: CGFloat = 0.6
    public static let detailMinimumScale: CGFloat = 0.7
}
