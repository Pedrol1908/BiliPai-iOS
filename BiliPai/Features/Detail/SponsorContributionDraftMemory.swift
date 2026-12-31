import Foundation

/// 上游 SponsorContributionDraftMemory.kt 的 Swift 对照：显式边界筛选、默认值恢复与同稿件同分P 5 分钟内草稿记忆。
let SPONSOR_CONTRIBUTION_DRAFT_MEMORY_TTL_MS: Int64 = 5 * 60 * 1000

struct SponsorContributionDraftMemoryEntry: Equatable {
    let id: Int
    let start: String?
    let end: String?
    let category: String
    let actionType: String
}

struct SponsorContributionExplicitBoundaries: Equatable {
    var starts: Set<Int> = []
    var ends: Set<Int> = []
}

func buildSponsorContributionMemoryEntries(drafts: [SponsorContributionDraftFields], explicit: SponsorContributionExplicitBoundaries) -> [SponsorContributionDraftMemoryEntry] {
    drafts.map { draft in
        SponsorContributionDraftMemoryEntry(
            id: draft.id,
            start: explicit.starts.contains(draft.id) ? draft.start : nil,
            end: explicit.ends.contains(draft.id) ? draft.end : nil,
            category: draft.category,
            actionType: draft.actionType
        )
    }
}

func resolveRestoredSponsorContributionDrafts(entries: [SponsorContributionDraftMemoryEntry], defaultStart: String, defaultEnd: String) -> [SponsorContributionDraftFields] {
    entries.map { entry in
        SponsorContributionDraftFields(id: entry.id, start: entry.start ?? defaultStart, end: entry.end ?? defaultEnd, category: entry.category, actionType: entry.actionType)
    }
}

final class SponsorContributionDraftMemory<Account: Equatable> {
    private let ttlMillis: Int64
    private let elapsedRealtime: () -> Int64
    private var account: Account? = nil
    private var bvid: String? = nil
    private var cid: Int64 = 0
    private var entries: [SponsorContributionDraftMemoryEntry] = []
    private var savedAtMillis: Int64 = 0

    init(ttlMillis: Int64 = SPONSOR_CONTRIBUTION_DRAFT_MEMORY_TTL_MS, elapsedRealtime: @escaping () -> Int64 = { Int64(Date().timeIntervalSince1970 * 1000) }) {
        self.ttlMillis = ttlMillis
        self.elapsedRealtime = elapsedRealtime
    }

    func bindAccount(_ identity: Account) -> Bool {
        if identity == account { return false }
        clear()
        account = identity
        return true
    }

    func belongsTo(_ identity: Account) -> Bool { identity == account }

    func remember(bvid: String, cid: Int64, entries: [SponsorContributionDraftMemoryEntry]) {
        if bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || cid <= 0 || entries.isEmpty { return }
        self.bvid = bvid
        self.cid = cid
        self.entries = entries
        savedAtMillis = elapsedRealtime()
    }

    func touch(bvid: String, cid: Int64) {
        if self.bvid != bvid || self.cid != cid || entries.isEmpty { return }
        savedAtMillis = elapsedRealtime()
    }

    func restore(bvid: String, cid: Int64) -> [SponsorContributionDraftMemoryEntry]? {
        if self.bvid != bvid || self.cid != cid || entries.isEmpty { return nil }
        let age = elapsedRealtime() - savedAtMillis
        if age < 0 || age > ttlMillis {
            clear()
            return nil
        }
        return entries
    }

    func clear() {
        bvid = nil
        cid = 0
        entries = []
        savedAtMillis = 0
    }
}