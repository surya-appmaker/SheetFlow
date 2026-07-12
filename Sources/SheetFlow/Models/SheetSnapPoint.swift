import CoreGraphics
import Foundation

/// A discrete snap position derived from a detent and resolved height.
public struct SheetSnapPoint: Hashable, Sendable, Identifiable {
    public let id: String
    public let detent: SheetDetent
    public let height: CGFloat

    public init(detent: SheetDetent, height: CGFloat) {
        self.id = detent.id
        self.detent = detent
        self.height = height
    }
}
