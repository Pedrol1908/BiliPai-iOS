import Foundation

/// 上游 list/HistoryPagingSource.kt 的 Swift 对照：历史分页游标（搜索页码 / 服务端 max+viewAt+business）与乐观删除编辑层。
struct HistoryPageKey: Equatable {
    var page: Int = 1
    var max: Int64 = 0
    var viewAt: Int64 = 0
    var business: String = ""
}

struct HistoryCursorInfo: Equatable {
    let max: Int64
    let viewAt: Int64
    let business: String
}

struct HistoryPageItem: Equatable {
    let renderKey: String
    let viewAt: Int64
}

struct HistoryPageResult: Equatable {
    let items: [HistoryPageItem]
    let cursor: HistoryCursorInfo?
}

func resolveNextHistoryPageKey(currentKey: HistoryPageKey, result: HistoryPageResult, searching: Bool, searchPageSize: Int = 20) -> HistoryPageKey? {
    if searching {
        if result.items.count < max(searchPageSize, 1) { return nil }
        var next = currentKey
        next.page = currentKey.page + 1
        return next
    }
    guard let cursor = result.cursor else { return nil }
    if cursor.max <= 0 || result.items.isEmpty { return nil }
    let next = HistoryPageKey(page: 1, max: cursor.max, viewAt: cursor.viewAt, business: cursor.business)
    if next == currentKey { return nil }
    return next
}

final class HistoryPresentationEdits {
    private var removed: [String: HistoryPageItem] = [:]

    func hide(_ items: [HistoryPageItem]) -> [String: HistoryPageItem] {
        var batch: [String: HistoryPageItem] = [:]
        for item in items { batch[item.renderKey] = item }
        for (key, item) in batch { removed[key] = item }
        return batch
    }

    func restore(batch: [String: HistoryPageItem], succeeded: Set<String> = []) {
        for (key, item) in batch {
            if !succeeded.contains(key), removed[key] == item { removed.removeValue(forKey: key) }
        }
    }

    func visible(_ items: [HistoryPageItem]) -> [HistoryPageItem] {
        items.filter { item in
            guard let previous = removed[item.renderKey] else { return true }
            return item.viewAt > previous.viewAt
        }
    }

    func clear() { removed.removeAll() }
}