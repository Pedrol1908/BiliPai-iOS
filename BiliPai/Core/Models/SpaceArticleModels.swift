import Foundation

// MARK: - 空间专栏（适配上游 SpaceArticleResponse / SpaceArticleItem）
struct SpaceArticleCover: Codable {
    let url: String?
    let width: FlexibleInt?
    let height: FlexibleInt?
}

struct SpaceArticleCategory: Codable {
    let id: FlexibleInt?
    let parentId: FlexibleInt?
    let name: String?

    enum CodingKeys: String, CodingKey {
        case id, name
        case parentId
    }
}

struct SpaceArticleAuthor: Codable {
    let mid: FlexibleInt?
    let name: String?
    let face: String?
}

struct SpaceArticleStats: Codable {
    let view: FlexibleInt?
    let favorite: FlexibleInt?
    let like: FlexibleInt?
    let dislike: FlexibleInt?
    let reply: FlexibleInt?
    let share: FlexibleInt?
    let coin: FlexibleInt?
    let dynamic: FlexibleInt?
}

struct SpaceArticleItem: Codable, Identifiable {
    let idValue: FlexibleInt?
    let opusId: FlexibleInt?
    let titleValue: String?
    let content: String?
    let summary: String?
    let bannerUrl: String?
    let cover: SpaceArticleCover?
    let jumpUrl: String?
    let templateId: FlexibleInt?
    let state: FlexibleInt?
    let author: SpaceArticleAuthor?
    let stats: SpaceArticleStats?
    let publishTime: FlexibleInt?
    let ctime: FlexibleInt?
    let mtime: FlexibleInt?
    let isLike: Bool?
    let imageUrls: [String]?
    let darkCover: SpaceArticleCover?
    let displayStats: [String]?

    enum CodingKeys: String, CodingKey {
        case idValue = "id"
        case opusId
        case titleValue = "title"
        case content, summary, cover, state, author, stats, ctime, mtime
        case bannerUrl
        case jumpUrl
        case templateId
        case publishTime
        case isLike
        case imageUrls
        case darkCover
        case displayStats
    }

    var numericId: Int { opusId?.value ?? idValue?.value ?? 0 }
    var id: String { "\(numericId)-\(displayTitle)" }
    var displayTitle: String {
        if let t = titleValue, !t.isEmpty { return t }
        if let c = content, !c.isEmpty { return c }
        return "专栏文章"
    }
    var displaySummary: String { summary ?? "" }
    var displayJumpUrl: String {
        if let u = jumpUrl, !u.isEmpty { return u }
        if numericId > 0 { return "https://www.bilibili.com/read/cv\(numericId)" }
        return ""
    }
    var displayImageUrls: [String] {
        if let imgs = imageUrls, !imgs.isEmpty { return imgs }
        var result: [String] = []
        if let b = bannerUrl, !b.isEmpty { result.append(b) }
        if let c = cover?.url, !c.isEmpty { result.append(c) }
        return result
    }
}

struct SpaceArticleData: Codable {
    let articles: [SpaceArticleItem]?
    let items: [SpaceArticleItem]?
    let pn: FlexibleInt?
    let ps: FlexibleInt?
    let total: FlexibleInt?
    let count: FlexibleInt?
    let hasMore: Bool?
    let offset: String?

    enum CodingKeys: String, CodingKey {
        case articles, items, pn, ps, total, count, offset
        case hasMore
    }

    var list: [SpaceArticleItem] { articles ?? items ?? [] }
    var totalCount: Int { total?.value ?? count?.value ?? 0 }
}

struct SpaceArticleResponse: Codable {
    let code: Int?
    let message: String?
    let data: SpaceArticleData?
}

struct SpaceArticlePage {
    let items: [SpaceArticleItem]
    let hasMore: Bool
    let total: Int
}
