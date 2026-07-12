import SwiftUI

/// Preference key used by scroll views to report whether content is at the top.
struct SheetScrollAtTopKey: PreferenceKey {
    static let defaultValue: Bool = true

    static func reduce(value: inout Bool, nextValue: () -> Bool) {
        value = value && nextValue()
    }
}

/// Bridges nested `ScrollView` drag with sheet drag when scrolled to top.
struct SheetScrollBridgeModifier: ViewModifier {
    @Binding var isScrollAtTop: Bool

    func body(content: Content) -> some View {
        content
            .background(
                GeometryReader { proxy in
                    Color.clear.preference(
                        key: SheetScrollAtTopKey.self,
                        value: proxy.frame(in: .named("SheetFlowScroll")).minY >= -1
                    )
                }
            )
            .onPreferenceChange(SheetScrollAtTopKey.self) { isScrollAtTop = $0 }
    }
}

public extension View {
    /// Marks a scroll container so SheetFlow can hand off drag gestures at the top.
    func sheetFlowScrollBridge(isAtTop: Binding<Bool>) -> some View {
        modifier(SheetScrollBridgeModifier(isScrollAtTop: isAtTop))
            .coordinateSpace(name: "SheetFlowScroll")
    }
}
