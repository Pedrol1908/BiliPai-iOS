import Foundation

/// 上游 space/SpaceDynamicNavigationPolicy.kt 的 Swift 对照：空间动态/专栏点击目标解析（转发外层优先、已知 cv 号优先于 opus 跳转链接）。
let SPACE_OPUS_ID_MIN_VALUE: Int64 = 1_000_000_000_000_000

enum SpaceDynamicClickAction: Equatable {
    case openVideo(bvid: String)
    case openArticle(articleId: Int64, title: String)
    case openDynamicDetail(dynamicId: String)
    case openUser(mid: Int64)
    case none
}

enum DynamicCardPrimaryAction: Equatable {
    case openVideo(bvid: String)
    case openArticle(articleId: Int64, title: String)
    case openDynamicDetail(dynamicId: String)
    case openUser(mid: Int64)
    case none
}

struct SpaceDynamicItemInput: Equatable {
    let idStr: String
    let type: String
    let primaryAction: DynamicCardPrimaryAction

    init(idStr: String, type: String = "", primaryAction: DynamicCardPrimaryAction = .none) {
        self.idStr = idStr
        self.type = type
        self.primaryAction = primaryAction
    }
}

/// 从外层卡片打开时优先转发帖本身；嵌套 orig 媒体仍由 DynamicCard 自身处理器解析。
func resolveSpaceDynamicClickAction(_ dynamic: SpaceDynamicItemInput) -> SpaceDynamicClickAction {
    switch dynamic.primaryAction {
    case .openVideo(let bvid):
        return .openVideo(bvid: bvid)
    case .openArticle(let articleId, let title):
        return .openArticle(articleId: articleId, title: title)
    case .openDynamicDetail(let dynamicId):
        let outerId = dynamic.idStr.trimmingCharacters(in: .whitespacesAndNewlines)
        if dynamic.type.lowercased() == "dynamic_type_forward" && !outerId.isEmpty {
            return .openDynamicDetail(dynamicId: outerId)
        }
        return .openDynamicDetail(dynamicId: dynamicId)
    case .openUser(let mid):
        return mid > 0 ? .openUser(mid: mid) : .none
    case .none:
        return .none
    }
}

struct SpaceArticleItemInput: Equatable {
    let id: Int64
    let title: String
    let jumpUrl: String

    init(id: Int64, title: String = "", jumpUrl: String = "") {
        self.id = id
        self.title = title
        self.jumpUrl = jumpUrl
    }
}

enum SpaceArticleJumpTarget: Equatable {
    case dynamic(String)
    case article(Int64)
}

func parseSpaceArticleJumpTarget(_ jumpUrl: String) -> SpaceArticleJumpTarget? {
    let url = jumpUrl.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !url.isEmpty else { return nil }
    let dynamicPrefixes = ["bilibili://following/detail/", "https://t.bilibili.com/", "http://t.bilibili.com/", "https://www.bilibili.com/opus/", "https://www.bilibili.com/dynamic/"]
    for prefix in dynamicPrefixes where url.hasPrefix(prefix) {
        let idPart = url.dropFirst(prefix.count).prefix { $0.isNumber }
        if !idPart.isEmpty { return .dynamic(String(idPart)) }
    }
    let articlePrefixes = ["bilibili://article/", "https://www.bilibili.com/read/cv", "http://www.bilibili.com/read/cv", "https://b23.tv/av"]
    for prefix in articlePrefixes where url.hasPrefix(prefix) {
        let idPart = url.dropFirst(prefix.count).prefix { $0.isNumber }
        if let value = Int64(idPart), value > 0 { return .article(value) }
    }
    return nil
}

func resolveSpaceArticleClickAction(_ article: SpaceArticleItemInput) -> SpaceDynamicClickAction {
    // 已知 cv 身份优先，迁移后的 opus 跳转链接不能覆盖专栏号。
    if article.id >= 1 && article.id < SPACE_OPUS_ID_MIN_VALUE {
        return .openArticle(articleId: article.id, title: article.title)
    }
    if let target = parseSpaceArticleJumpTarget(article.jumpUrl) {
        switch target {
        case .dynamic(let dynamicId): return .openDynamicDetail(dynamicId: dynamicId)
        case .article(let articleId): return .openArticle(articleId: articleId, title: article.title)
        }
    }
    guard article.id > 0 else { return .none }
    if article.id >= SPACE_OPUS_ID_MIN_VALUE {
        return .openDynamicDetail(dynamicId: String(article.id))
    }
    return .openArticle(articleId: article.id, title: article.title)
}