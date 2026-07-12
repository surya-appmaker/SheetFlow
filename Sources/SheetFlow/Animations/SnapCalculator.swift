import CoreGraphics
import Foundation

/// Computes snap targets from velocity, translation, and detent geometry.
///
/// Implements intelligent snap behavior:
/// - Fast swipe down → dismiss (when allowed)
/// - Fast swipe between detents → jump in swipe direction
/// - Slow drag → nearest detent
public struct SnapCalculator: Sendable {
    public init() {}

    public func snapPoints(
        for detents: [SheetDetent],
        containerHeight: CGFloat,
        contentHeight: CGFloat?
    ) -> [SheetSnapPoint] {
        let points = detents.map {
            SheetSnapPoint(
                detent: $0,
                height: $0.resolvedHeight(
                    containerHeight: containerHeight,
                    contentHeight: contentHeight
                )
            )
        }
        return points.sorted { $0.height < $1.height }
    }

    public func resolveTarget(
        currentHeight: CGFloat,
        proposedHeight: CGFloat,
        velocity: CGFloat,
        snapPoints: [SheetSnapPoint],
        gesture: SheetGestureConfig,
        isDismissible: Bool
    ) -> SnapDecision {
        guard let lowest = snapPoints.first, let highest = snapPoints.last else {
            return .dismiss
        }

        // Positive velocity = dragging downward (height decreasing).
        let downward = velocity > 0

        if gesture.intelligentSnap, abs(velocity) >= gesture.fastSwipeVelocity {
            if downward {
                if isDismissible,
                   (velocity >= gesture.dismissVelocityThreshold
                    || proposedHeight <= lowest.height - gesture.dismissDistanceThreshold * 0.35) {
                    return .dismiss
                }
                return .snap(nearestLower(than: currentHeight, in: snapPoints) ?? lowest)
            } else {
                return .snap(nearestHigher(than: currentHeight, in: snapPoints) ?? highest)
            }
        }

        if isDismissible,
           proposedHeight <= lowest.height - gesture.dismissDistanceThreshold
            || (downward && velocity >= gesture.dismissVelocityThreshold
                && proposedHeight < lowest.height) {
            return .dismiss
        }

        let clamped = min(max(proposedHeight, lowest.height * 0.5), highest.height)
        return .snap(nearest(to: clamped, in: snapPoints))
    }

    public func applyRubberBand(
        height: CGFloat,
        minHeight: CGFloat,
        maxHeight: CGFloat,
        coefficient: CGFloat,
        upwardResistance: CGFloat
    ) -> CGFloat {
        if height < minHeight {
            let overflow = minHeight - height
            return minHeight - rubberBand(offset: overflow, dimension: minHeight, coefficient: coefficient)
        }
        if height > maxHeight {
            let overflow = height - maxHeight
            return maxHeight + rubberBand(
                offset: overflow,
                dimension: maxHeight,
                coefficient: upwardResistance
            )
        }
        return height
    }

    private func rubberBand(offset: CGFloat, dimension: CGFloat, coefficient: CGFloat) -> CGFloat {
        let dim = max(dimension, 1)
        return (1 - (1 / ((offset * coefficient / dim) + 1))) * dim
    }

    private func nearest(to height: CGFloat, in points: [SheetSnapPoint]) -> SheetSnapPoint {
        points.min(by: { abs($0.height - height) < abs($1.height - height) })!
    }

    private func nearestLower(than height: CGFloat, in points: [SheetSnapPoint]) -> SheetSnapPoint? {
        points.filter { $0.height < height - 1 }.max(by: { $0.height < $1.height })
    }

    private func nearestHigher(than height: CGFloat, in points: [SheetSnapPoint]) -> SheetSnapPoint? {
        points.filter { $0.height > height + 1 }.min(by: { $0.height < $1.height })
    }
}

/// Outcome of a snap calculation.
public enum SnapDecision: Equatable, Sendable {
    case snap(SheetSnapPoint)
    case dismiss
}
