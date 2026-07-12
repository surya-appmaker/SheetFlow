import SwiftUI

/// Visual grabber / drag indicator at the top of the sheet.
struct DragIndicatorView: View {
    let appearance: SheetAppearance

    var body: some View {
        Capsule(style: .continuous)
            .fill(appearance.dragIndicatorColor)
            .frame(
                width: appearance.dragIndicatorWidth,
                height: appearance.dragIndicatorHeight
            )
            .padding(.top, 10)
            .padding(.bottom, 6)
            .accessibilityHidden(true)
    }
}

#Preview {
    DragIndicatorView(appearance: .default)
}
