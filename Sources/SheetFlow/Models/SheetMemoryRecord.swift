import Foundation

/// Persisted memory of a user's last selected detent for a sheet identity.
public struct SheetMemoryRecord: Codable, Hashable, Sendable {
    public let sheetID: String
    public let detentID: String
    public let updatedAt: Date

    public init(sheetID: String, detentID: String, updatedAt: Date = Date()) {
        self.sheetID = sheetID
        self.detentID = detentID
        self.updatedAt = updatedAt
    }
}
