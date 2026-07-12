import Foundation

/// Namespace marker and version metadata for SheetFlow.
public enum SheetFlow {
    /// Semantic version of the package.
    public static let version = "1.0.0"

    /// Convenience builders for common configurations.
    public enum Presets {
        public static let card = SheetConfiguration(
            detents: [.medium, .large],
            style: .bottom
        )

        public static let floating = SheetConfiguration.floating()

        public static let fullScreen = SheetConfiguration.fullScreen()

        public static let compact = SheetConfiguration(
            detents: [.small, .medium],
            style: .bottom
        )

        public static let intrinsic = SheetConfiguration(
            detents: [.intrinsic()],
            style: .bottom
        )
    }
}
