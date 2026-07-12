import SwiftUI
import UIKit

public extension UIViewController {
    /// Presents a SheetFlow sheet from UIKit.
    ///
    /// ```swift
    /// presentSheetFlow {
    ///     Text("Hello from UIKit")
    /// }
    /// ```
    @MainActor
    func presentSheetFlow<Content: View>(
        configuration: SheetConfiguration = .default,
        animated: Bool = true,
        completion: (() -> Void)? = nil,
        @ViewBuilder content: @escaping () -> Content
    ) {
        let controller = SheetFlowViewController(
            configuration: configuration,
            content: content
        )
        present(controller, animated: animated, completion: completion)
    }

    /// Presents a SheetFlow sheet with explicit detents from UIKit.
    @MainActor
    func presentSheetFlow<Content: View>(
        detents: [SheetDetent],
        style: SheetPresentationStyle = .bottom,
        animated: Bool = true,
        completion: (() -> Void)? = nil,
        @ViewBuilder content: @escaping () -> Content
    ) {
        presentSheetFlow(
            configuration: SheetConfiguration(detents: detents, style: style),
            animated: animated,
            completion: completion,
            content: content
        )
    }
}
