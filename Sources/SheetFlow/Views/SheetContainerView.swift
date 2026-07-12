import SwiftUI

/// The chrome and content surface of a presented SheetFlow sheet.
struct SheetContainerView<Content: View>: View {
    @ObservedObject var coordinator: SheetCoordinator
    let adaptive: PlatformAdaptive
    let isScrollAtTop: Bool
    let onDismiss: () -> Void
    @ViewBuilder let content: () -> Content

    var body: some View {
        let appearance = coordinator.configuration.appearance
        let style = coordinator.configuration.style
        let height = max(coordinator.state.presentedHeight, 0)

        VStack(spacing: 0) {
            if coordinator.configuration.prefersGrabberVisible,
               appearance.showsDragIndicator,
               style != .fullScreen {
                DragIndicatorView(appearance: appearance)
            }

            content()
                .background(ContentHeightReader(height: $coordinator.contentHeight))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .frame(maxWidth: sheetMaxWidth(adaptive: adaptive), alignment: .center)
        .frame(height: style == .fullScreen ? adaptive.containerSize.height : height, alignment: .top)
        .background(appearance.backgroundColor)
        .clipShape(sheetShape(appearance: appearance, style: style))
        .shadow(
            color: style == .fullScreen ? .clear : appearance.shadowColor,
            radius: appearance.shadowRadius,
            x: 0,
            y: appearance.shadowYOffset
        )
        .padding(edgeInsets(for: style, appearance: appearance))
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .modifier(
            SheetDragGestureModifier(
                coordinator: coordinator,
                isScrollAtTop: isScrollAtTop,
                onDismiss: onDismiss
            )
        )
        .accessibilityElement(children: .contain)
        .accessibilityLabel(
            coordinator.configuration.accessibilityLabel ?? "Bottom sheet"
        )
        .accessibilityAddTraits(.isModal)
        .offset(y: offsetY)
        .animation(coordinator.animator.presentationAnimation(), value: coordinator.state.presentedHeight)
        .animation(coordinator.animator.morphAnimation(), value: coordinator.state.currentDetent)
    }

    private var offsetY: CGFloat {
        if coordinator.state.phase == .dismissed || coordinator.state.phase == .dismissing {
            return adaptive.containerSize.height
        }
        return 0
    }

    private func sheetMaxWidth(adaptive: PlatformAdaptive) -> CGFloat {
        if coordinator.configuration.style == .fullScreen {
            return adaptive.containerSize.width
        }
        return adaptive.preferredSheetMaxWidth
    }

    private func sheetShape(appearance: SheetAppearance, style: SheetPresentationStyle) -> UnevenRoundedRectangleCompat {
        switch style {
        case .fullScreen:
            return UnevenRoundedRectangleCompat(top: 0, bottom: 0)
        case .floating:
            return UnevenRoundedRectangleCompat(
                top: appearance.cornerRadius,
                bottom: appearance.cornerRadius
            )
        case .bottom:
            return UnevenRoundedRectangleCompat(top: appearance.cornerRadius, bottom: 0)
        }
    }

    private func edgeInsets(
        for style: SheetPresentationStyle,
        appearance: SheetAppearance
    ) -> EdgeInsets {
        switch style {
        case .floating:
            return appearance.floatingInsets
        case .bottom, .fullScreen:
            return EdgeInsets()
        }
    }
}

/// Rounded rectangle compatible with iOS 15 (top-only or all corners).
struct UnevenRoundedRectangleCompat: Shape {
    var top: CGFloat
    var bottom: CGFloat

    func path(in rect: CGRect) -> Path {
        let tr = min(top, min(rect.width, rect.height) / 2)
        let br = min(bottom, min(rect.width, rect.height) / 2)
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + tr, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - tr, y: rect.minY))
        path.addArc(
            center: CGPoint(x: rect.maxX - tr, y: rect.minY + tr),
            radius: tr,
            startAngle: .degrees(-90),
            endAngle: .degrees(0),
            clockwise: false
        )
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - br))
        path.addArc(
            center: CGPoint(x: rect.maxX - br, y: rect.maxY - br),
            radius: br,
            startAngle: .degrees(0),
            endAngle: .degrees(90),
            clockwise: false
        )
        path.addLine(to: CGPoint(x: rect.minX + br, y: rect.maxY))
        path.addArc(
            center: CGPoint(x: rect.minX + br, y: rect.maxY - br),
            radius: br,
            startAngle: .degrees(90),
            endAngle: .degrees(180),
            clockwise: false
        )
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + tr))
        path.addArc(
            center: CGPoint(x: rect.minX + tr, y: rect.minY + tr),
            radius: tr,
            startAngle: .degrees(180),
            endAngle: .degrees(270),
            clockwise: false
        )
        path.closeSubpath()
        return path
    }
}
