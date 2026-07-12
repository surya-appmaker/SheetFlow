import SwiftUI

public extension View {
    /// Applies common accessibility affordances for sheet chrome.
    func sheetFlowAccessibility(
        label: String,
        hint: String? = nil
    ) -> some View {
        accessibilityElement(children: .contain)
            .accessibilityLabel(label)
            .accessibilityHint(hint ?? "Swipe down to dismiss")
            .accessibilityAddTraits(.isModal)
    }
}
