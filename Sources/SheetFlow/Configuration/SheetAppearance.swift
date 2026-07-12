import SwiftUI
import UIKit

/// Visual appearance knobs for a SheetFlow sheet.
public struct SheetAppearance: Equatable, Sendable {
    public var cornerRadius: CGFloat
    public var backgroundColor: Color
    public var shadowColor: Color
    public var shadowRadius: CGFloat
    public var shadowYOffset: CGFloat
    public var floatingInsets: EdgeInsets
    public var showsDragIndicator: Bool
    public var dragIndicatorColor: Color
    public var dragIndicatorWidth: CGFloat
    public var dragIndicatorHeight: CGFloat

    public init(
        cornerRadius: CGFloat = 16,
        backgroundColor: Color = Color(.systemBackground),
        shadowColor: Color = Color.black.opacity(0.18),
        shadowRadius: CGFloat = 16,
        shadowYOffset: CGFloat = -2,
        floatingInsets: EdgeInsets = EdgeInsets(top: 12, leading: 12, bottom: 12, trailing: 12),
        showsDragIndicator: Bool = true,
        dragIndicatorColor: Color = Color.secondary.opacity(0.45),
        dragIndicatorWidth: CGFloat = 36,
        dragIndicatorHeight: CGFloat = 5
    ) {
        self.cornerRadius = cornerRadius
        self.backgroundColor = backgroundColor
        self.shadowColor = shadowColor
        self.shadowRadius = shadowRadius
        self.shadowYOffset = shadowYOffset
        self.floatingInsets = floatingInsets
        self.showsDragIndicator = showsDragIndicator
        self.dragIndicatorColor = dragIndicatorColor
        self.dragIndicatorWidth = dragIndicatorWidth
        self.dragIndicatorHeight = dragIndicatorHeight
    }

    public static let `default` = SheetAppearance()
}
