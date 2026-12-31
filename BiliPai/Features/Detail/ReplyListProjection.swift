import Foundation

/// 上游 video/viewmodel/CommentContentProjection.kt 的 Swift 对照：评论/楼中楼投影缓存与过滤（内容、规则与身份快照一致时复用结果）。
struct ReplyProjectionContent<Item: Equatable>: Equatable {
    var items: [Item]
    var baseItems: [Item] = []
    var root: Item? = nil
    var anchor: Item? = nil

    init(items: [Item], baseItems: [Item] = [], root: Item? = nil, anchor: Item? = nil) {
        self.items = items
        self.baseItems = baseItems
        self.root = root
        self.anchor = anchor
    }
}

final class ReplyListProjection<Item: Equatable> {
    private struct CacheKey: Equatable {
        let content: ReplyProjectionContent<Item>
        let rulesKey: String
        let upMid: Int64
        let viewerMid: Int64
        let keepThreadContext: Bool
    }

    private var cachedKey: CacheKey?
    private var cachedOutput: ReplyProjectionContent<Item>?

    func project(content: ReplyProjectionContent<Item>, rulesKey: String, upMid: Int64 = 0, viewerMid: Int64 = 0, keepThreadContext: Bool = false, filter: (Item) -> Item?) -> ReplyProjectionContent<Item> {
        let key = CacheKey(content: content, rulesKey: rulesKey, upMid: upMid, viewerMid: viewerMid, keepThreadContext: keepThreadContext)
        if key == cachedKey, let output = cachedOutput { return output }
        let output = ReplyProjectionContent(
            items: content.items.compactMap(filter),
            baseItems: content.baseItems.compactMap(filter),
            root: content.root.flatMap(filter),
            anchor: content.anchor.flatMap(filter)
        )
        cachedKey = key
        cachedOutput = output
        return output
    }

    func project(items: [Item], rulesKey: String, upMid: Int64 = 0, viewerMid: Int64 = 0, keepThreadContext: Bool = false, filter: (Item) -> Item?) -> [Item] {
        project(content: ReplyProjectionContent(items: items), rulesKey: rulesKey, upMid: upMid, viewerMid: viewerMid, keepThreadContext: keepThreadContext, filter: filter).items
    }
}