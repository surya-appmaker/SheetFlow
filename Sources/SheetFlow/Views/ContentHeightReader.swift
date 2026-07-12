import SwiftUI

/// Measures intrinsic content height for `.intrinsic` detents.
struct ContentHeightReader: View {
    @Binding var height: CGFloat

    var body: some View {
        GeometryReader { proxy in
            Color.clear
                .preference(key: ContentHeightKey.self, value: proxy.size.height)
        }
        .onPreferenceChange(ContentHeightKey.self) { newValue in
            if abs(newValue - height) > 0.5 {
                height = newValue
            }
        }
    }
}

struct ContentHeightKey: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}
