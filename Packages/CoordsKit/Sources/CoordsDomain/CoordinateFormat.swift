import Foundation

public enum CoordinateFormat: String, CaseIterable, Sendable {
    case dms = "DMS"
    case utm = "UTM"
    case mgrs = "MGRS"

    public var next: CoordinateFormat {
        let all = Self.allCases
        let index = all.firstIndex(of: self) ?? 0
        return all[(index + 1) % all.count]
    }
}
