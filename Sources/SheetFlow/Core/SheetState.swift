import Foundation

/// Lifecycle and interaction state of a presented sheet.
public enum SheetPhase: Equatable, Sendable {
    case dismissed
    case presenting
    case presented
    case dragging
    case snapping
    case dismissing
    case morphing
}

/// Runtime state observed by views and managers.
public struct SheetState: Equatable, Sendable {
    public var id: String
    public var phase: SheetPhase
    public var currentDetent: SheetDetent?
    public var translation: CGFloat
    public var presentedHeight: CGFloat
    public var isKeyboardVisible: Bool
    public var keyboardHeight: CGFloat

    public init(id: String = UUID().uuidString) {
        self.id = id
        self.phase = .dismissed
        self.currentDetent = nil
        self.translation = 0
        self.presentedHeight = 0
        self.isKeyboardVisible = false
        self.keyboardHeight = 0
    }

    public mutating func reset() {
        phase = .dismissed
        currentDetent = nil
        translation = 0
        presentedHeight = 0
        isKeyboardVisible = false
        keyboardHeight = 0
    }
}
