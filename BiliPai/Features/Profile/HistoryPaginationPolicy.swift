import Foundation

/// 上游 HistoryPaginationPolicy.kt 的 Swift 对照：历史分页按 render key 去重后追加。
struct HistoryPaginationItem: Equatable {
    var renderKey: String = ""
}

enum HistoryPaginationPolicy {
    static func filterAppendableHistoryItems(currentRenderKeys: Set<String>, incomingItems: [HistoryPaginationItem]) -> [HistoryPaginationItem] {
        var seenKeys = Set<String>()
        for key in currentRenderKeys {
            let trimmed = key.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty { seenKeys.insert(trimmed) }
        }
        return incomingItems.filter { seenKeys.insert($0.renderKey).inserted }
    }
}