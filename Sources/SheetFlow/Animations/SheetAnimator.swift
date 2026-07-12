import SwiftUI

/// Centralizes animation selection with Reduce Motion awareness.
@MainActor
public struct SheetAnimator {
    public let configuration: SheetAnimationConfig

    public init(configuration: SheetAnimationConfig = .default) {
        self.configuration = configuration
    }

    public func presentationAnimation() -> Animation {
        resolved(configuration.spring)
    }

    public func snapAnimation() -> Animation {
        resolved(configuration.spring)
    }

    public func dismissalAnimation() -> Animation {
        if configuration.respectsReduceMotion, ReduceMotion.isEnabled {
            return .easeOut(duration: 0.15)
        }
        return .easeIn(duration: configuration.dismissalDuration)
    }

    public func morphAnimation() -> Animation {
        resolved(
            .spring(
                response: configuration.response * 1.1,
                dampingFraction: configuration.dampingFraction,
                blendDuration: configuration.blendDuration
            )
        )
    }

    private func resolved(_ animation: Animation) -> Animation {
        if configuration.respectsReduceMotion, ReduceMotion.isEnabled {
            return .easeInOut(duration: 0.2)
        }
        return animation
    }
}
