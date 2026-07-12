import Foundation

/// Relative importance used by the queue manager when deciding which sheet wins.
public struct SheetPriority: Comparable, Hashable, Sendable, RawRepresentable {
    public let rawValue: Int

    public init(rawValue: Int) {
        self.rawValue = rawValue
    }

    public static let low = SheetPriority(rawValue: 0)
    public static let normal = SheetPriority(rawValue: 100)
    public static let high = SheetPriority(rawValue: 200)
    public static let critical = SheetPriority(rawValue: 300)

    public static func < (lhs: SheetPriority, rhs: SheetPriority) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}
