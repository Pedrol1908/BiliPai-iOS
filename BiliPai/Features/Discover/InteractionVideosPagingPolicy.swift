import Foundation

/// 上游 list/InteractionVideosPagingSource.kt 的 Swift 对照：点赞/投币列表按服务端页码加载，按 bvid/ID 去重且重复页不再无限推进。
struct InteractionVideoPageItem: Equatable {
    let bvid: String
    let id: Int64

    var dedupeKey: String {
        let trimmed = bvid.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? String(id) : trimmed
    }
}

struct InteractionVideosPageResult: Equatable {
    let items: [InteractionVideoPageItem]
    let pageNumber: Int
}

struct InteractionVideosPageOutput: Equatable {
    let items: [InteractionVideoPageItem]
    let nextPage: Int?
}

struct InteractionVideosPagingState {
    private var seenKeys: Set<String> = []

    mutating func resolvePage(number: Int, page: InteractionVideosPageResult, pageSize: Int) -> InteractionVideosPageOutput {
        var newItems: [InteractionVideoPageItem] = []
        for item in page.items {
            if seenKeys.insert(item.dedupeKey).inserted { newItems.append(item) }
        }
        let hasFullPage = page.items.count >= max(pageSize, 1)
        let nextPage = (hasFullPage && !newItems.isEmpty) ? number + 1 : nil
        return InteractionVideosPageOutput(items: newItems, nextPage: nextPage)
    }
}