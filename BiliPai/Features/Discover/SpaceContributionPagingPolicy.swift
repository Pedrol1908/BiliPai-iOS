import Foundation

/// 上游 space/SpaceContributionPagingSource.kt 的 Swift 对照：空间投稿分页按 itemKey 去重、fresh 为空即终止并推进页码。
struct SpaceContributionPage<Item: Equatable>: Equatable {
    var number: Int
    var items: [Item]
    var total: Int
    var hasMore: Bool
    var offset: String = ""
}

struct SpaceContributionPageOutput<Item: Equatable>: Equatable {
    let page: SpaceContributionPage<Item>
    let nextNumber: Int?
}

struct SpaceContributionPagingState<Item: Equatable> {
    private var seen: Set<Int64> = []

    mutating func resolvePage(number: Int, page: SpaceContributionPage<Item>, itemKey: (Item) -> Int64) -> SpaceContributionPageOutput<Item> {
        let fresh = page.items.filter { seen.insert(itemKey($0)).inserted }
        let more = page.hasMore && !fresh.isEmpty
        var updated = page
        updated.items = fresh
        updated.hasMore = more
        return SpaceContributionPageOutput(page: updated, nextNumber: more ? number + 1 : nil)
    }
}