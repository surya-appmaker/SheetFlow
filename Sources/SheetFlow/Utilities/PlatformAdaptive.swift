import SwiftUI

/// Adaptive metrics for iPhone / iPad / landscape / split view.
@MainActor
public struct PlatformAdaptive {
    public let horizontalSizeClass: UserInterfaceSizeClass?
    public let verticalSizeClass: UserInterfaceSizeClass?
    public let containerSize: CGSize

    public init(
        horizontalSizeClass: UserInterfaceSizeClass?,
        verticalSizeClass: UserInterfaceSizeClass?,
        containerSize: CGSize
    ) {
        self.horizontalSizeClass = horizontalSizeClass
        self.verticalSizeClass = verticalSizeClass
        self.containerSize = containerSize
    }

    public var isCompactWidth: Bool {
        horizontalSizeClass == .compact || containerSize.width < 600
    }

    public var isLandscape: Bool {
        containerSize.width > containerSize.height
    }

    public var isPadLike: Bool {
        horizontalSizeClass == .regular && containerSize.width >= 700
    }

    /// Preferred max width for floating / regular-width sheets.
    public var preferredSheetMaxWidth: CGFloat {
        if isPadLike {
            return min(540, containerSize.width * 0.55)
        }
        if isLandscape && !isCompactWidth {
            return min(480, containerSize.width * 0.5)
        }
        return containerSize.width
    }

    public func adjustedDetents(_ detents: [SheetDetent]) -> [SheetDetent] {
        guard isLandscape, isCompactWidth else { return detents }
        // In compact landscape, prefer larger fractions so content remains usable.
        return detents.map { detent in
            switch detent {
            case .small: return .fraction(0.45)
            case .medium: return .fraction(0.7)
            case .large: return .fraction(0.95)
            default: return detent
            }
        }
    }
}
