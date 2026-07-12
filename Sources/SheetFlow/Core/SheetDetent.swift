import CoreGraphics
import Foundation

/// Defines a sheet height (detent) relative to the available presentation space.
///
/// Detents are resolved against the container height at presentation time,
/// enabling fixed, fractional, and content-driven sizes.
public enum SheetDetent: Hashable, Sendable, Identifiable {
    /// Approximately 25% of the available height.
    case small
    /// Approximately 50% of the available height.
    case medium
    /// Approximately 90% of the available height.
    case large
    /// Occupies the full available height (edge-to-edge).
    case fullScreen
    /// A fixed point height.
    case fixed(CGFloat)
    /// A fraction of the available height in `0...1`.
    case fraction(CGFloat)
    /// Sized to fit intrinsic content, optionally capped.
    case intrinsic(maxFraction: CGFloat = 0.9)
    /// A named custom detent for snap-point identity.
    case custom(id: String, height: CGFloat)

    public var id: String {
        switch self {
        case .small: return "small"
        case .medium: return "medium"
        case .large: return "large"
        case .fullScreen: return "fullScreen"
        case .fixed(let value): return "fixed-\(value)"
        case .fraction(let value): return "fraction-\(value)"
        case .intrinsic(let max): return "intrinsic-\(max)"
        case .custom(let id, _): return "custom-\(id)"
        }
    }

    /// Resolves this detent into an absolute height for the given container.
    /// - Parameters:
    ///   - containerHeight: Usable vertical space for the sheet.
    ///   - contentHeight: Measured content height when using `.intrinsic`.
    public func resolvedHeight(
        containerHeight: CGFloat,
        contentHeight: CGFloat? = nil
    ) -> CGFloat {
        guard containerHeight > 0 else { return 0 }

        let raw: CGFloat
        switch self {
        case .small:
            raw = containerHeight * 0.25
        case .medium:
            raw = containerHeight * 0.5
        case .large:
            raw = containerHeight * 0.9
        case .fullScreen:
            raw = containerHeight
        case .fixed(let height):
            raw = height
        case .fraction(let fraction):
            raw = containerHeight * min(max(fraction, 0), 1)
        case .intrinsic(let maxFraction):
            let measured = contentHeight ?? containerHeight * 0.4
            raw = min(measured, containerHeight * min(max(maxFraction, 0), 1))
        case .custom(_, let height):
            raw = height
        }

        return min(max(raw, 0), containerHeight)
    }
}

extension SheetDetent {
    /// Default progressive detents used when none are supplied.
    public static let `default`: [SheetDetent] = [.medium, .large]
}
