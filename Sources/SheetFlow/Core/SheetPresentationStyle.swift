import Foundation

/// Visual presentation style for a SheetFlow sheet.
public enum SheetPresentationStyle: Hashable, Sendable {
    /// Standard bottom sheet flush with the screen edges.
    case bottom
    /// Floating sheet inset from edges with elevated shadow.
    case floating
    /// Full-bleed edge-to-edge coverage.
    case fullScreen
}
