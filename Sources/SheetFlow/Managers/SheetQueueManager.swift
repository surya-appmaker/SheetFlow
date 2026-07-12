import Combine
import Foundation

/// Manages sequential presentation of multiple sheets with priority overrides.
///
/// Example flow: Login → Payment → Confirmation.
@MainActor
public final class SheetQueueManager: ObservableObject {
    public static let shared = SheetQueueManager()

    @Published public private(set) var queue: [SheetQueueItem] = []
    @Published public private(set) var activeSheetID: String?

    public init() {}

    /// Enqueues a sheet. Higher priority items jump ahead; critical can preempt.
    @discardableResult
    public func enqueue(
        sheetID: String,
        priority: SheetPriority = .normal,
        preempt: Bool = false
    ) -> SheetQueueItem {
        let item = SheetQueueItem(sheetID: sheetID, priority: priority)
        let shouldPreempt = preempt || priority >= .critical

        if shouldPreempt {
            queue.insert(item, at: 0)
            activeSheetID = sheetID
            return item
        }

        if let index = queue.firstIndex(where: { $0.priority < priority }) {
            queue.insert(item, at: index)
        } else {
            queue.append(item)
        }

        if activeSheetID == nil {
            activateNext()
        }
        return item
    }

    public func complete(sheetID: String) {
        queue.removeAll { $0.sheetID == sheetID }
        if activeSheetID == sheetID {
            activeSheetID = nil
            activateNext()
        }
    }

    public func cancel(sheetID: String) {
        complete(sheetID: sheetID)
    }

    public func cancelAll() {
        queue.removeAll()
        activeSheetID = nil
    }

    public func isActive(_ sheetID: String) -> Bool {
        activeSheetID == sheetID
    }

    public func contains(_ sheetID: String) -> Bool {
        queue.contains { $0.sheetID == sheetID }
    }

    private func activateNext() {
        guard activeSheetID == nil, let next = queue.first else { return }
        activeSheetID = next.sheetID
    }
}
