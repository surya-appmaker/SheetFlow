import SwiftUI

public extension View {
    /// Presents a SheetFlow bottom sheet when `isPresented` is `true`.
    ///
    /// ```swift
    /// .sheetFlow(isPresented: $show) {
    ///     Text("Hello")
    /// }
    /// ```
    func sheetFlow<Content: View>(
        isPresented: Binding<Bool>,
        configuration: SheetConfiguration = .default,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        modifier(
            SheetFlowModifier(
                isPresented: isPresented,
                configuration: configuration,
                sheetContent: content
            )
        )
    }

    /// Presents a SheetFlow sheet with explicit detents.
    func sheetFlow<Content: View>(
        isPresented: Binding<Bool>,
        detents: [SheetDetent],
        style: SheetPresentationStyle = .bottom,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        sheetFlow(
            isPresented: isPresented,
            configuration: SheetConfiguration(detents: detents, style: style),
            content: content
        )
    }

    /// Presents a SheetFlow sheet driven by an optional identifiable item.
    func sheetFlow<Item: Identifiable, Content: View>(
        item: Binding<Item?>,
        configuration: @escaping (Item) -> SheetConfiguration = { _ in .default },
        @ViewBuilder content: @escaping (Item) -> Content
    ) -> some View {
        modifier(
            SheetFlowItemModifier(
                item: item,
                configurationBuilder: configuration,
                sheetContent: content
            )
        )
    }

    /// Morphs the nearest active sheet to a new detent when available via environment.
    func sheetFlowMorph(to detent: SheetDetent, coordinator: SheetCoordinator) -> some View {
        onAppear {
            withAnimation(coordinator.animator.morphAnimation()) {
                coordinator.morph(to: detent)
            }
        }
    }
}

/// Programmatic control surface exposed to sheet content.
@MainActor
public struct SheetFlowProxy {
    private let coordinator: SheetCoordinator
    private let dismissAction: () -> Void

    public init(coordinator: SheetCoordinator, dismiss: @escaping () -> Void) {
        self.coordinator = coordinator
        self.dismissAction = dismiss
    }

    public var state: SheetState { coordinator.state }
    public var currentDetent: SheetDetent? { coordinator.state.currentDetent }
    public var snapPoints: [SheetSnapPoint] { coordinator.snapPoints }

    public func dismiss() {
        dismissAction()
    }

    public func morph(to detent: SheetDetent) {
        withAnimation(coordinator.animator.morphAnimation()) {
            coordinator.morph(to: detent)
        }
    }

    public func snap(to detent: SheetDetent) {
        morph(to: detent)
    }
}

private struct SheetFlowProxyKey: EnvironmentKey {
    static let defaultValue: SheetFlowProxy? = nil
}

public extension EnvironmentValues {
    var sheetFlowProxy: SheetFlowProxy? {
        get { self[SheetFlowProxyKey.self] }
        set { self[SheetFlowProxyKey.self] = newValue }
    }
}
