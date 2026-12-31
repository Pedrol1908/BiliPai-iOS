import Foundation

/// 上游 HistoryDeletePolicy.kt 的 Swift 对照：历史记录 render/lookup/delete key、删除动画模式、会话与并行度。
enum HistoryBusinessKind: String, Equatable {
    case archive, pgc, cheese, live, article, unknown
}

struct HistoryDeleteItem: Equatable {
    var videoBvid: String = ""
    var videoId: Int64 = 0
    var business: HistoryBusinessKind = .unknown
    var seasonId: Int64 = 0
    var roomId: Int64 = 0
}

enum HistoryDeleteAnimationMode: Equatable {
    case singleDissolve, batchDissolve, directDelete
}

struct HistoryDeleteSession: Equatable {
    let targetKeys: Set<String>
    let completedKeys: Set<String>
    let animationMode: HistoryDeleteAnimationMode
}

enum HistoryDeletePolicy {
    static func resolveHistoryRenderKey(_ item: HistoryDeleteItem) -> String {
        let bvid = item.videoBvid.trimmingCharacters(in: .whitespacesAndNewlines)
        if !bvid.isEmpty { return bvid }
        let fallbackId: Int64
        switch item.business {
        case .archive: fallbackId = item.videoId
        case .pgc, .cheese: fallbackId = item.seasonId > 0 ? item.seasonId : item.videoId
        case .live: fallbackId = item.roomId > 0 ? item.roomId : item.videoId
        case .article, .unknown: fallbackId = item.videoId
        }
        let businessTag = item.business.rawValue.isEmpty ? "unknown" : item.business.rawValue
        return businessTag + "_" + String(max(fallbackId, 0))
    }

    static func resolveHistoryLookupKey(_ item: HistoryDeleteItem) -> String {
        let bvid = item.videoBvid.trimmingCharacters(in: .whitespacesAndNewlines)
        return !bvid.isEmpty ? bvid : resolveHistoryRenderKey(item)
    }

    static func resolveHistoryDeleteKid(_ item: HistoryDeleteItem) -> String? {
        let prefix: String
        let targetId: Int64
        switch item.business {
        case .archive: prefix = "archive"; targetId = item.videoId
        case .pgc: prefix = "pgc"; targetId = item.seasonId
        case .cheese: prefix = "cheese"; targetId = item.seasonId > 0 ? item.seasonId : item.videoId
        case .live: prefix = "live"; targetId = item.roomId
        case .article: prefix = "article"; targetId = item.videoId
        case .unknown:
            if !item.videoBvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { prefix = "archive"; targetId = item.videoId }
            else { return nil }
        }
        if targetId <= 0 { return nil }
        return prefix + "_" + String(targetId)
    }

    static func resolveHistoryDeleteAnimationMode(itemCount: Int, dissolveAnimationSafe: Bool = true) -> HistoryDeleteAnimationMode {
        if !dissolveAnimationSafe || itemCount <= 0 { return .directDelete }
        if itemCount == 1 { return .singleDissolve }
        return .batchDissolve
    }

    static func resolveDeleteBatchParallelism(itemCount: Int) -> Int {
        if itemCount >= 24 { return 4 }
        if itemCount >= 8 { return 3 }
        if itemCount >= 2 { return 2 }
        return 1
    }

    static func createHistoryDeleteSession(targetKeys: Set<String>, dissolveAnimationSafe: Bool = true, visibleKeys: Set<String>? = nil) -> HistoryDeleteSession? {
        var normalizedKeys = Set<String>()
        for key in targetKeys {
            let trimmed = key.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty { normalizedKeys.insert(trimmed) }
        }
        if normalizedKeys.isEmpty { return nil }
        let visible = visibleKeys ?? targetKeys
        let normalizedVisible = Set(visible.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) })
        return HistoryDeleteSession(targetKeys: normalizedKeys, completedKeys: normalizedKeys.subtracting(normalizedVisible), animationMode: resolveHistoryDeleteAnimationMode(itemCount: normalizedKeys.count, dissolveAnimationSafe: dissolveAnimationSafe))
    }

    static func shouldJiggleHistoryDeleteCards(_ animationMode: HistoryDeleteAnimationMode) -> Bool { animationMode == .singleDissolve }
    static func shouldCollapseHistoryDeleteCard(_ animationMode: HistoryDeleteAnimationMode) -> Bool { animationMode == .singleDissolve }

    static func shouldFinalizeBatchHistoryDelete(targetKeys: Set<String>, completedKeys: Set<String>) -> Bool {
        !targetKeys.isEmpty && targetKeys.isSubset(of: completedKeys)
    }

    static func reduceHistoryDeleteSessionOnAnimationComplete(session: HistoryDeleteSession, completedKey: String) -> HistoryDeleteSession {
        let normalized = completedKey.trimmingCharacters(in: .whitespacesAndNewlines)
        if normalized.isEmpty || !session.targetKeys.contains(normalized) { return session }
        return HistoryDeleteSession(targetKeys: session.targetKeys, completedKeys: session.completedKeys.union([normalized]), animationMode: session.animationMode)
    }

    static func resolveActiveHistoryDeleteKeys(session: HistoryDeleteSession?) -> Set<String> {
        guard let session = session else { return [] }
        return session.targetKeys.subtracting(session.completedKeys)
    }

    static func shouldKeepHistoryDeletePlaceholderHidden(session: HistoryDeleteSession?, key: String) -> Bool {
        guard let session = session else { return false }
        let normalized = key.trimmingCharacters(in: .whitespacesAndNewlines)
        if normalized.isEmpty { return false }
        return session.targetKeys.contains(normalized) && !session.completedKeys.contains(normalized)
    }
}