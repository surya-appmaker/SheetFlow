import SwiftUI

/// Complete configuration object for advanced SheetFlow presentation.
public struct SheetConfiguration: Equatable, Sendable {
    public var sheetID: String
    public var detents: [SheetDetent]
    public var initialDetent: SheetDetent?
    public var style: SheetPresentationStyle
    public var appearance: SheetAppearance
    public var background: SheetBackgroundInteraction
    public var animation: SheetAnimationConfig
    public var gesture: SheetGestureConfig
    public var priority: SheetPriority
    public var remembersPosition: Bool
    public var isDismissible: Bool
    public var prefersGrabberVisible: Bool
    public var handlesKeyboard: Bool
    public var keyboardAvoidancePadding: CGFloat
    public var enablesHaptics: Bool
    public var nestsWithParent: Bool
    public var accessibilityLabel: String?

    public init(
        sheetID: String = UUID().uuidString,
        detents: [SheetDetent] = SheetDetent.default,
        initialDetent: SheetDetent? = nil,
        style: SheetPresentationStyle = .bottom,
        appearance: SheetAppearance = .default,
        background: SheetBackgroundInteraction = .default,
        animation: SheetAnimationConfig = .default,
        gesture: SheetGestureConfig = .default,
        priority: SheetPriority = .normal,
        remembersPosition: Bool = true,
        isDismissible: Bool = true,
        prefersGrabberVisible: Bool = true,
        handlesKeyboard: Bool = true,
        keyboardAvoidancePadding: CGFloat = 8,
        enablesHaptics: Bool = true,
        nestsWithParent: Bool = true,
        accessibilityLabel: String? = nil
    ) {
        self.sheetID = sheetID
        self.detents = detents.isEmpty ? SheetDetent.default : detents
        self.initialDetent = initialDetent
        self.style = style
        self.appearance = appearance
        self.background = background
        self.animation = animation
        self.gesture = gesture
        self.priority = priority
        self.remembersPosition = remembersPosition
        self.isDismissible = isDismissible
        self.prefersGrabberVisible = prefersGrabberVisible
        self.handlesKeyboard = handlesKeyboard
        self.keyboardAvoidancePadding = keyboardAvoidancePadding
        self.enablesHaptics = enablesHaptics
        self.nestsWithParent = nestsWithParent
        self.accessibilityLabel = accessibilityLabel
    }

    public static let `default` = SheetConfiguration()

    public static func floating(
        detents: [SheetDetent] = [.medium, .large]
    ) -> SheetConfiguration {
        var config = SheetConfiguration(detents: detents, style: .floating)
        config.appearance.cornerRadius = 20
        config.appearance.shadowRadius = 24
        return config
    }

    public static func fullScreen(
        isDismissible: Bool = true
    ) -> SheetConfiguration {
        SheetConfiguration(
            detents: [.fullScreen],
            style: .fullScreen,
            isDismissible: isDismissible,
            prefersGrabberVisible: false
        )
    }
}
