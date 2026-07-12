import SwiftUI

/// Spring and timing parameters used for sheet transitions.
public struct SheetAnimationConfig: Equatable, Sendable {
    public var response: Double
    public var dampingFraction: Double
    public var blendDuration: Double
    public var presentationDuration: Double
    public var dismissalDuration: Double
    public var respectsReduceMotion: Bool

    public init(
        response: Double = 0.38,
        dampingFraction: Double = 0.86,
        blendDuration: Double = 0.15,
        presentationDuration: Double = 0.35,
        dismissalDuration: Double = 0.28,
        respectsReduceMotion: Bool = true
    ) {
        self.response = response
        self.dampingFraction = dampingFraction
        self.blendDuration = blendDuration
        self.presentationDuration = presentationDuration
        self.dismissalDuration = dismissalDuration
        self.respectsReduceMotion = respectsReduceMotion
    }

    public var spring: Animation {
        .spring(response: response, dampingFraction: dampingFraction, blendDuration: blendDuration)
    }

    public static let `default` = SheetAnimationConfig()
    public static let snappy = SheetAnimationConfig(response: 0.28, dampingFraction: 0.82)
    public static let gentle = SheetAnimationConfig(response: 0.5, dampingFraction: 0.92)
}
