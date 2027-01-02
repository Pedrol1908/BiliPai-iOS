import Foundation

/// 上游 space/CollectionDetailPagingSource.kt 的 Swift 对照：收藏夹详情分页（最早优先先读总数再从末页向前翻；随机漫游洗牌后按 2 页批预加载并去重）。
let FAVORITE_RANDOM_BATCH_PAGE_COUNT = 2

struct CollectionDetailSpecSeededGenerator: RandomNumberGenerator {
    var state: UInt64
    init(seed: UInt64) { self.state = seed }
    mutating func next() -> UInt64 {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return state >> 33
    }
}

struct CollectionDetailServerPageSpec: Equatable {
    var items: [String]
    var hasMore: Bool
    var invalidCount: Int = 0
}

func resolveCollectionDetailPageOrder(totalPages: Int, oldestFirst: Bool, randomBrowse: Bool, randomSeed: UInt64) -> [Int] {
    guard totalPages > 0 else { return [] }
    let pages = Array(1...totalPages)
    if randomBrowse {
        var rng = CollectionDetailSpecSeededGenerator(seed: randomSeed)
        return pages.shuffled(using: &rng)
    }
    return oldestFirst ? pages.reversed() : pages
}

func resolveCollectionDetailRandomBatchSlots(totalPages: Int, batchCount: Int = FAVORITE_RANDOM_BATCH_PAGE_COUNT, randomSeed: UInt64) -> [(mediaId: Int64, pageNumber: Int)] {
    let ordered = resolveCollectionDetailPageOrder(totalPages: totalPages, oldestFirst: false, randomBrowse: true, randomSeed: randomSeed)
    let batch = Array(ordered.prefix(max(batchCount, 1)))
    return batch.enumerated().map { (Int64($0.offset + 1), $0.element) }
}

func dedupeCollectionDetailItems(existing: [String], incoming: [String]) -> (items: [String], duplicateCount: Int) {
    let seen = Set(existing)
    var result = existing
    var duplicates = 0
    for item in incoming {
        if seen.contains(item) { duplicates += 1 } else { result.append(item) }
    }
    return (result, duplicates)
}