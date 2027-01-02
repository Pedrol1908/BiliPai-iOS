import Foundation

/// 上游 space/SpaceVideoPagingSource.kt 的 Swift 对照：空间视频分页键/页块、按 bvid（缺省 aid）去重与首屏种子接续。
struct SpaceVideoPageKey: Equatable { var number: Int? = nil }

struct SpaceVideoPageChunk: Equatable {
    var number: Int
    var items: [SpaceVideoItemInput]
    var total: Int
}

struct SpaceVideoPagingState: Equatable {
    private(set) var seenKeys: Set<String> = []

    /// 过滤已出现条目；页内全为新条目才允许推进下一页。
mutating func acceptChunk(_ chunk: SpaceVideoPageChunk, order: SpaceVideoSortOrder, pageSize: Int) -> (items: [SpaceVideoItemInput], nextKey: SpaceVideoPageKey?)? {
        var fresh: [SpaceVideoItemInput] = []
        for item in chunk.items {
            let key = item.bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? String(item.aid ?? 0) : item.bvid
            if seenKeys.insert(key).inserted { fresh.append(item) }
        }
        if fresh.isEmpty { return nil }
        let nextNumber = resolveNextSpaceVideoPageNumber(order: order, number: chunk.number, total: chunk.total, pageSize: pageSize)
        return (fresh, nextNumber.map { SpaceVideoPageKey(number: $0) })
    }

    mutating func reset() { seenKeys.removeAll() }
}

/// 最新优先页码递增；最早优先按服务端页码递减；无更多返回 nil。
func resolveNextSpaceVideoPageNumber(order: SpaceVideoSortOrder, number: Int, total: Int, pageSize: Int) -> Int? {
    let size = max(pageSize, 1)
    if total > 0 && number * size >= total { return nil }
    switch order {
    case .oldestPubdate:
        return number > 1 ? number - 1 : nil
    default:
        return number + 1
    }
}

func resolveSpaceVideoPagingSeedCount(_ seed: SpaceVideoPageChunk?) -> Int { seed?.items.count ?? 0 }