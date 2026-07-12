import CoreGraphics
import Foundation

/// Gesture tuning for drag, rubber-banding, and velocity dismissal.
public struct SheetGestureConfig: Equatable, Sendable {
    /// Minimum downward velocity (pt/s) that triggers dismissal.
    public var dismissVelocityThreshold: CGFloat
    /// Distance past the lowest snap point that begins dismissal.
    public var dismissDistanceThreshold: CGFloat
    /// Rubber-band resistance when dragging past bounds (higher = stiffer).
    public var rubberBandCoefficient: CGFloat
    /// Resistance applied while dragging upward past the tallest detent.
    public var upwardResistance: CGFloat
    /// When `true`, slow drags snap to nearest detent; fast swipes use velocity.
    public var intelligentSnap: Bool
    /// Velocity (pt/s) above which intent is considered a "fast swipe".
    public var fastSwipeVelocity: CGFloat
    /// Enables interactive drag-to-dismiss.
    public var isDragEnabled: Bool

    public init(
        dismissVelocityThreshold: CGFloat = 900,
        dismissDistanceThreshold: CGFloat = 120,
        rubberBandCoefficient: CGFloat = 0.55,
        upwardResistance: CGFloat = 0.35,
        intelligentSnap: Bool = true,
        fastSwipeVelocity: CGFloat = 650,
        isDragEnabled: Bool = true
    ) {
        self.dismissVelocityThreshold = dismissVelocityThreshold
        self.dismissDistanceThreshold = dismissDistanceThreshold
        self.rubberBandCoefficient = rubberBandCoefficient
        self.upwardResistance = upwardResistance
        self.intelligentSnap = intelligentSnap
        self.fastSwipeVelocity = fastSwipeVelocity
        self.isDragEnabled = isDragEnabled
    }

    public static let `default` = SheetGestureConfig()
}
