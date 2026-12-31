import Foundation

/// 上游 CompletionKeepsakeStore.kt 的 Swift 对照：本地完结纪念短评存储（按账号 mid 隔离，最多 120 条）。
enum CompletionKeepsakeStore {
    private static let prefsName = "completion_keepsakes"
    static let maxRecordsPerAccount = 120

    private static var defaults: UserDefaults { UserDefaults(suiteName: prefsName) ?? .standard }

    private static func accountKey(_ accountMid: Int64?) -> String { "records_" + String(accountMid ?? 0) }
    private static func dismissedKey(_ accountMid: Int64?) -> String { "dismissed_" + String(accountMid ?? 0) }

    static func loadRecords(accountMid: Int64? = nil) -> [CompletionKeepsakeRecord] {
        guard let data = defaults.data(forKey: accountKey(accountMid)), let records = try? JSONDecoder().decode([CompletionKeepsakeRecord].self, from: data) else { return [] }
        return records
    }

    private static func loadDismissed(accountMid: Int64?) -> Set<String> {
        Set(defaults.stringArray(forKey: dismissedKey(accountMid)) ?? [])
    }

    private static func saveDismissed(_ dismissed: Set<String>, accountMid: Int64?) {
        defaults.set(Array(dismissed), forKey: dismissedKey(accountMid))
    }

    static func shouldPrompt(keepsakeId: String, accountMid: Int64? = nil) -> Bool {
        if loadDismissed(accountMid: accountMid).contains(keepsakeId) { return false }
        return !loadRecords(accountMid: accountMid).contains(where: { $0.id == keepsakeId })
    }

    static func markDismissed(keepsakeId: String, accountMid: Int64? = nil) {
        var dismissed = loadDismissed(accountMid: accountMid)
        dismissed.insert(keepsakeId)
        saveDismissed(dismissed, accountMid: accountMid)
    }

    static func saveRecord(_ record: CompletionKeepsakeRecord, accountMid: Int64? = nil) {
        let existing = loadRecords(accountMid: accountMid).filter { $0.id != record.id }
        let updated = Array(([record] + existing).prefix(maxRecordsPerAccount))
        if let data = try? JSONEncoder().encode(updated) { defaults.set(data, forKey: accountKey(accountMid)) }
        var dismissed = loadDismissed(accountMid: accountMid)
        dismissed.insert(record.id)
        saveDismissed(dismissed, accountMid: accountMid)
    }

    static func deleteRecord(keepsakeId: String, accountMid: Int64? = nil) {
        let updated = loadRecords(accountMid: accountMid).filter { $0.id != keepsakeId }
        if let data = try? JSONEncoder().encode(updated) { defaults.set(data, forKey: accountKey(accountMid)) }
    }
}