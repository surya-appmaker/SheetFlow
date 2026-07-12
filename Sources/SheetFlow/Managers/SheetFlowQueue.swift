import SwiftUI

/// Environment-driven helpers for queue and priority presentation flows.
public enum SheetFlowQueue {
    /// Enqueues a sheet identity and returns whether it should present now.
    @MainActor
    public static func requestPresentation(
        sheetID: String,
        priority: SheetPriority = .normal,
        preempt: Bool = false,
        queue: SheetQueueManager = .shared
    ) -> Bool {
        queue.enqueue(sheetID: sheetID, priority: priority, preempt: preempt)
        return queue.isActive(sheetID)
    }

    @MainActor
    public static func complete(
        sheetID: String,
        queue: SheetQueueManager = .shared
    ) {
        queue.complete(sheetID: sheetID)
    }
}

public extension View {
    /// Gates presentation on ``SheetQueueManager`` so sheets play in order.
    ///
    /// Bind `isPresented` as usual; SheetFlow only shows the sheet while it is
    /// the active queue item.
    func sheetFlowQueued<Content: View>(
        isPresented: Binding<Bool>,
        sheetID: String,
        priority: SheetPriority = .normal,
        configuration: SheetConfiguration = .default,
        queue: SheetQueueManager = .shared,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        modifier(
            SheetFlowQueuedModifier(
                isPresented: isPresented,
                sheetID: sheetID,
                priority: priority,
                configuration: {
                    var config = configuration
                    config.sheetID = sheetID
                    config.priority = priority
                    return config
                }(),
                queue: queue,
                sheetContent: content
            )
        )
    }
}

struct SheetFlowQueuedModifier<SheetContent: View>: ViewModifier {
    @Binding var isPresented: Bool
    let sheetID: String
    let priority: SheetPriority
    let configuration: SheetConfiguration
    @ObservedObject var queue: SheetQueueManager
    @ViewBuilder let sheetContent: () -> SheetContent

    @State private var enqueued = false

    private var shouldShow: Binding<Bool> {
        Binding(
            get: { isPresented && queue.isActive(sheetID) },
            set: { newValue in
                if !newValue {
                    isPresented = false
                    queue.complete(sheetID: sheetID)
                    enqueued = false
                }
            }
        )
    }

    func body(content: Content) -> some View {
        content
            .sheetFlow(isPresented: shouldShow, configuration: configuration, content: sheetContent)
            .onChange(of: isPresented) { presented in
                if presented && !enqueued {
                    queue.enqueue(sheetID: sheetID, priority: priority)
                    enqueued = true
                } else if !presented && enqueued {
                    queue.complete(sheetID: sheetID)
                    enqueued = false
                }
            }
    }
}
