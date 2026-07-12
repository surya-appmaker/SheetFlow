import Foundation

/// Persists the last selected detent per sheet identity.
@MainActor
public final class SheetMemoryStore: ObservableObject {
    public static let shared = SheetMemoryStore()

    private let defaults: UserDefaults
    private let storageKey = "SheetFlow.MemoryStore"

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    public func remember(sheetID: String, detent: SheetDetent) {
        var records = loadAll()
        records[sheetID] = SheetMemoryRecord(sheetID: sheetID, detentID: detent.id)
        save(records)
    }

    public func recalledDetent(
        sheetID: String,
        from available: [SheetDetent]
    ) -> SheetDetent? {
        guard let record = loadAll()[sheetID] else { return nil }
        return available.first { $0.id == record.detentID }
    }

    public func forget(sheetID: String) {
        var records = loadAll()
        records.removeValue(forKey: sheetID)
        save(records)
    }

    public func clearAll() {
        defaults.removeObject(forKey: storageKey)
    }

    private func loadAll() -> [String: SheetMemoryRecord] {
        guard let data = defaults.data(forKey: storageKey) else { return [:] }
        return (try? JSONDecoder().decode([String: SheetMemoryRecord].self, from: data)) ?? [:]
    }

    private func save(_ records: [String: SheetMemoryRecord]) {
        guard let data = try? JSONEncoder().encode(records) else { return }
        defaults.set(data, forKey: storageKey)
    }
}
