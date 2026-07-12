import SwiftUI
import UIKit

/// Material presets usable in sheet backgrounds without relying on `Material` Equatable synthesis.
public enum SheetMaterialStyle: String, Equatable, Sendable {
    case ultraThin
    case thin
    case regular
    case thick
    case ultraThick

    @MainActor
    var material: Material {
        switch self {
        case .ultraThin: return .ultraThinMaterial
        case .thin: return .thinMaterial
        case .regular: return .regularMaterial
        case .thick: return .thickMaterial
        case .ultraThick: return .ultraThickMaterial
        }
    }
}

/// Backdrop presentation options for the dimming/blur layer behind a sheet.
public enum SheetBackgroundStyle: Equatable, Sendable {
    case dimmed(opacity: Double)
    case material(SheetMaterialStyle)
    case blur(style: BlurStyle, intensity: CGFloat)
    case clear
    case custom

    /// Sendable wrapper around common UIBlurEffect styles.
    public enum BlurStyle: String, Equatable, Sendable {
        case light
        case dark
        case regular
        case prominent
        case systemMaterial
        case systemThinMaterial
        case systemThickMaterial
        case systemChromeMaterial

        public var uiBlurStyle: UIBlurEffect.Style {
            switch self {
            case .light: return .light
            case .dark: return .dark
            case .regular: return .regular
            case .prominent: return .prominent
            case .systemMaterial: return .systemMaterial
            case .systemThinMaterial: return .systemThinMaterial
            case .systemThickMaterial: return .systemThickMaterial
            case .systemChromeMaterial: return .systemChromeMaterial
            }
        }
    }
}

/// Controls how taps and gestures on the background are handled.
public struct SheetBackgroundInteraction: Equatable, Sendable {
    /// When `true`, taps outside dismiss the sheet.
    public var dismissOnTap: Bool
    /// When `true`, background content remains hit-testable.
    public var allowsBackgroundInteraction: Bool
    /// Opacity applied to the dimming layer for `.dimmed`.
    public var dimmingOpacity: Double
    /// Visual backdrop style.
    public var style: SheetBackgroundStyle

    public init(
        dismissOnTap: Bool = true,
        allowsBackgroundInteraction: Bool = false,
        dimmingOpacity: Double = 0.35,
        style: SheetBackgroundStyle = .dimmed(opacity: 0.35)
    ) {
        self.dismissOnTap = dismissOnTap
        self.allowsBackgroundInteraction = allowsBackgroundInteraction
        self.dimmingOpacity = dimmingOpacity
        self.style = style
    }

    public static let `default` = SheetBackgroundInteraction()
}
