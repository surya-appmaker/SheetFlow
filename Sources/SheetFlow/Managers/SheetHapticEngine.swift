import UIKit

/// Optional haptic feedback for snap and dismiss events.
@MainActor
public final class SheetHapticEngine {
    public static let shared = SheetHapticEngine()

    private let light = UIImpactFeedbackGenerator(style: .light)
    private let medium = UIImpactFeedbackGenerator(style: .medium)
    private let selection = UISelectionFeedbackGenerator()

    public init() {
        light.prepare()
        medium.prepare()
        selection.prepare()
    }

    public func snap() {
        selection.selectionChanged()
        selection.prepare()
    }

    public func dismiss() {
        light.impactOccurred()
        light.prepare()
    }

    public func present() {
        medium.impactOccurred(intensity: 0.6)
        medium.prepare()
    }
}
