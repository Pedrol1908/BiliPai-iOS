import Foundation

/// 上游 dynamic/DynamicPagingSource.kt 的 Swift 对照：动态时间线偏移分页（visitedOffsets 防环、刷新保留旧尾）与页面交互回填合并。
struct DynamicFeedItem: Equatable {
    let idStr: String
    let key: String
    let payload: String

    init(idStr: String, key: String? = nil, payload: String = "") {
        self.idStr = idStr
        self.key = key ?? idStr
        self.payload = payload
    }
}

struct DynamicFeedPage: Equatable {
    var items: [DynamicFeedItem]
    var nextOffset: String
    var hasMore: Bool

    init(items: [DynamicFeedItem] = [], nextOffset: String = "", hasMore: Bool = false) {
        self.items = items
        self.nextOffset = nextOffset
        self.hasMore = hasMore
    }
}

struct DynamicFeedPageOutput: Equatable {
    let page: DynamicFeedPage
    let nextOffset: String?
}

func dynamicFeedItemKey(_ item: DynamicFeedItem) -> String {
    item.key.isEmpty ? item.idStr : item.key
}

struct DynamicPagingState {
    let updateBaseline: String
    let previousTail: DynamicFeedPage?
    private var visitedOffsets: Set<String> = []

    init(updateBaseline: String = "", previousTail: DynamicFeedPage? = nil) {
        self.updateBaseline = updateBaseline
        self.previousTail = previousTail
    }

    func baselineForRequest(offset: String) -> String {
        offset.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? updateBaseline : ""
    }

    mutating func resolvePage(offset: String, loaded: DynamicFeedPage, preserveTail: Bool) -> DynamicFeedPageOutput {
        var page = loaded
        let isBlankOffset = offset.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        if isBlankOffset, let tail = previousTail, preserveTail {
            page.nextOffset = tail.nextOffset
            page.hasMore = tail.hasMore
        }
        visitedOffsets.insert(offset)
        let trimmedNext = page.nextOffset.trimmingCharacters(in: .whitespacesAndNewlines)
        let next: String? = (page.hasMore && !trimmedNext.isEmpty && !visitedOffsets.contains(page.nextOffset)) ? page.nextOffset : nil
        page.hasMore = next != nil
        return DynamicFeedPageOutput(page: page, nextOffset: next)
    }
}

func reconcileDynamicPageItems(incoming: [DynamicFeedItem], requestItems: [DynamicFeedItem], currentItems: [DynamicFeedItem], removedIds: Set<String>) -> [DynamicFeedItem] {
    let before = Dictionary(requestItems.map { (dynamicFeedItemKey($0), $0) }, uniquingKeysWith: { _, last in last })
    let current = Dictionary(currentItems.map { (dynamicFeedItemKey($0), $0) }, uniquingKeysWith: { _, last in last })
    return incoming.filter { !removedIds.contains($0.idStr) }.map { item in
        let key = dynamicFeedItemKey(item)
        if let original = before[key], let edited = current[key], edited != original { return edited }
        return item
    }
}