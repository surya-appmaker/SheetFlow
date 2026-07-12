import Foundation

/// A queued sheet request managed by ``SheetQueueManager``.
public struct SheetQueueItem: Identifiable, Sendable {
    public let id: UUID
    public let sheetID: String
    public let priority: SheetPriority
    public let createdAt: Date

    public init(
        id: UUID = UUID(),
        sheetID: String,
        priority: SheetPriority = .normal,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.sheetID = sheetID
        self.priority = priority
        self.createdAt = createdAt
    }
}
