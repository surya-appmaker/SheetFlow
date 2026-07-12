import Combine
import SwiftUI

/// Coordinates presentation lifecycle, snap math, memory, and nested stacking.
@MainActor
public final class SheetCoordinator: ObservableObject {
    @Published public var state: SheetState
    @Published public var contentHeight: CGFloat = 0
    @Published public private(set) var snapPoints: [SheetSnapPoint] = []

    public let configuration: SheetConfiguration
    public let snapCalculator = SnapCalculator()
    public let animator: SheetAnimator
    public let memoryStore: SheetMemoryStore
    public let queueManager: SheetQueueManager
    public private(set) var nestingLevel: Int

    private var containerHeight: CGFloat = 0

    public init(
        configuration: SheetConfiguration,
        nestingLevel: Int = 0,
        memoryStore: SheetMemoryStore = .shared,
        queueManager: SheetQueueManager = .shared
    ) {
        self.configuration = configuration
        self.nestingLevel = nestingLevel
        self.memoryStore = memoryStore
        self.queueManager = queueManager
        self.state = SheetState(id: configuration.sheetID)
        self.animator = SheetAnimator(configuration: configuration.animation)
    }

    public func updateContainerHeight(_ height: CGFloat, adaptive: PlatformAdaptive) {
        containerHeight = max(height, 0)
        let detents = adaptive.adjustedDetents(configuration.detents)
        snapPoints = snapCalculator.snapPoints(
            for: detents,
            containerHeight: usableHeight(adaptive: adaptive),
            contentHeight: contentHeight > 0 ? contentHeight : nil
        )
    }

    public func usableHeight(adaptive: PlatformAdaptive) -> CGFloat {
        var height = containerHeight
        if configuration.handlesKeyboard, state.keyboardHeight > 0 {
            height -= state.keyboardHeight + configuration.keyboardAvoidancePadding
        }
        if configuration.style == .floating {
            let insets = configuration.appearance.floatingInsets
            height -= insets.top + insets.bottom
        }
        return max(height, 0)
    }

    public func initialDetent() -> SheetDetent {
        if configuration.remembersPosition,
           let remembered = memoryStore.recalledDetent(
            sheetID: configuration.sheetID,
            from: configuration.detents
           ) {
            return remembered
        }
        if let initial = configuration.initialDetent,
           configuration.detents.contains(initial) {
            return initial
        }
        return configuration.detents.first ?? .medium
    }

    public func present() {
        let detent = initialDetent()
        let height = height(for: detent)
        state.phase = .presenting
        state.currentDetent = detent
        state.presentedHeight = height
        state.translation = 0
        state.phase = .presented
        if configuration.enablesHaptics {
            SheetHapticEngine.shared.present()
        }
    }

    public func dismiss(completion: (() -> Void)? = nil) {
        state.phase = .dismissing
        if configuration.enablesHaptics {
            SheetHapticEngine.shared.dismiss()
        }
        state.presentedHeight = 0
        state.phase = .dismissed
        state.reset()
        queueManager.complete(sheetID: configuration.sheetID)
        completion?()
    }

    public func morph(to detent: SheetDetent) {
        guard configuration.detents.contains(where: { $0 == detent }) else { return }
        state.phase = .morphing
        state.currentDetent = detent
        state.presentedHeight = height(for: detent)
        rememberCurrent()
        state.phase = .presented
        if configuration.enablesHaptics {
            SheetHapticEngine.shared.snap()
        }
    }

    public func applyDrag(translation: CGFloat) {
        guard configuration.gesture.isDragEnabled else { return }
        state.phase = .dragging
        state.translation = translation

        let current = height(for: state.currentDetent ?? initialDetent())
        let proposed = current - translation
        let minH = snapPoints.first?.height ?? 0
        let maxH = snapPoints.last?.height ?? current

        state.presentedHeight = snapCalculator.applyRubberBand(
            height: proposed,
            minHeight: minH,
            maxHeight: maxH,
            coefficient: configuration.gesture.rubberBandCoefficient,
            upwardResistance: configuration.gesture.upwardResistance
        )
    }

    public func endDrag(velocity: CGFloat, onDismiss: () -> Void) {
        let decision = snapCalculator.resolveTarget(
            currentHeight: height(for: state.currentDetent ?? initialDetent()),
            proposedHeight: state.presentedHeight,
            velocity: velocity,
            snapPoints: snapPoints,
            gesture: configuration.gesture,
            isDismissible: configuration.isDismissible
        )

        state.translation = 0

        switch decision {
        case .dismiss:
            onDismiss()
        case .snap(let point):
            state.phase = .snapping
            state.currentDetent = point.detent
            state.presentedHeight = point.height
            rememberCurrent()
            state.phase = .presented
            if configuration.enablesHaptics {
                SheetHapticEngine.shared.snap()
            }
        }
    }

    public func height(for detent: SheetDetent) -> CGFloat {
        if let match = snapPoints.first(where: { $0.detent == detent }) {
            return match.height
        }
        return detent.resolvedHeight(
            containerHeight: max(containerHeight, 1),
            contentHeight: contentHeight > 0 ? contentHeight : nil
        )
    }

    public func rememberCurrent() {
        guard configuration.remembersPosition, let detent = state.currentDetent else { return }
        memoryStore.remember(sheetID: configuration.sheetID, detent: detent)
    }

    public func updateKeyboard(height: CGFloat, isVisible: Bool) {
        guard configuration.handlesKeyboard else { return }
        state.keyboardHeight = height
        state.isKeyboardVisible = isVisible
        if let detent = state.currentDetent {
            state.presentedHeight = self.height(for: detent)
        }
    }
}
