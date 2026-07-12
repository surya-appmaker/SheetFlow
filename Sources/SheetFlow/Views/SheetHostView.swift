import SwiftUI

/// Hosts background + sheet chrome and wires coordinator lifecycle.
struct SheetHostView<Content: View>: View {
    @Binding var isPresented: Bool
    @StateObject private var coordinator: SheetCoordinator
    @StateObject private var keyboard = KeyboardObserver()
    @State private var isScrollAtTop = true
    @State private var isVisible = false

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    private let nestingLevel: Int
    private let content: () -> Content

    init(
        isPresented: Binding<Bool>,
        configuration: SheetConfiguration,
        nestingLevel: Int = 0,
        @ViewBuilder content: @escaping () -> Content
    ) {
        _isPresented = isPresented
        self.nestingLevel = nestingLevel
        _coordinator = StateObject(
            wrappedValue: SheetCoordinator(
                configuration: configuration,
                nestingLevel: nestingLevel
            )
        )
        self.content = content
    }

    var body: some View {
        GeometryReader { proxy in
            let adaptive = PlatformAdaptive(
                horizontalSizeClass: horizontalSizeClass,
                verticalSizeClass: verticalSizeClass,
                containerSize: proxy.size
            )

            ZStack(alignment: .bottom) {
                if isVisible {
                    SheetBackgroundView(
                        interaction: coordinator.configuration.background,
                        progress: backgroundProgress,
                        onTap: requestDismiss
                    )
                    .transition(.opacity)

                    SheetContainerView(
                        coordinator: coordinator,
                        adaptive: adaptive,
                        isScrollAtTop: isScrollAtTop,
                        onDismiss: requestDismiss,
                        content: content
                    )
                    .environment(\.sheetFlowNestingLevel, nestingLevel + 1)
                    .environment(
                        \.sheetFlowProxy,
                        SheetFlowProxy(coordinator: coordinator, dismiss: requestDismiss)
                    )
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .onAppear {
                coordinator.updateContainerHeight(proxy.size.height, adaptive: adaptive)
                if isPresented {
                    show(adaptive: adaptive, containerHeight: proxy.size.height)
                }
            }
            .onChange(of: proxy.size) { newSize in
                let updated = PlatformAdaptive(
                    horizontalSizeClass: horizontalSizeClass,
                    verticalSizeClass: verticalSizeClass,
                    containerSize: newSize
                )
                coordinator.updateContainerHeight(newSize.height, adaptive: updated)
                if isVisible, let detent = coordinator.state.currentDetent {
                    coordinator.state.presentedHeight = coordinator.height(for: detent)
                }
            }
            .onChange(of: coordinator.contentHeight) { _ in
                coordinator.updateContainerHeight(proxy.size.height, adaptive: adaptive)
                if isVisible, let detent = coordinator.state.currentDetent {
                    withAnimation(coordinator.animator.snapAnimation()) {
                        coordinator.state.presentedHeight = coordinator.height(for: detent)
                    }
                }
            }
            .onChange(of: keyboard.keyboardHeight) { height in
                withAnimation(.easeOut(duration: keyboard.animationDuration)) {
                    coordinator.updateKeyboard(height: height, isVisible: keyboard.isVisible)
                    coordinator.updateContainerHeight(proxy.size.height, adaptive: adaptive)
                }
            }
            .onChange(of: isPresented) { presented in
                if presented {
                    show(adaptive: adaptive, containerHeight: proxy.size.height)
                } else {
                    hide()
                }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(isVisible)
    }

    private var backgroundProgress: CGFloat {
        let maxHeight = max(coordinator.snapPoints.last?.height ?? 1, 1)
        return min(max(coordinator.state.presentedHeight / maxHeight, 0), 1)
    }

    private func show(adaptive: PlatformAdaptive, containerHeight: CGFloat) {
        coordinator.updateContainerHeight(containerHeight, adaptive: adaptive)
        isVisible = true
        withAnimation(coordinator.animator.presentationAnimation()) {
            coordinator.present()
        }
    }

    private func requestDismiss() {
        guard coordinator.configuration.isDismissible else { return }
        isPresented = false
    }

    private func hide() {
        withAnimation(coordinator.animator.dismissalAnimation()) {
            coordinator.dismiss()
            isVisible = false
        }
    }
}

// MARK: - Nesting Environment

struct SheetFlowNestingLevelKey: EnvironmentKey {
    static let defaultValue: Int = 0
}

extension EnvironmentValues {
    var sheetFlowNestingLevel: Int {
        get { self[SheetFlowNestingLevelKey.self] }
        set { self[SheetFlowNestingLevelKey.self] = newValue }
    }
}
