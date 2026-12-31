import Foundation

// MARK: - 番剧点评（适配上游 BangumiReviewModels.kt）
struct BangumiReviewVip: Codable {
    let status: FlexibleInt?
    let type: FlexibleInt?
}

struct BangumiReviewAuthor: Codable {
    let mid: FlexibleInt?
    let uname: String?
    let avatar: String?
    let level: FlexibleInt?
    let vip: BangumiReviewVip?
}

struct BangumiReviewStat: Codable {
    let likes: FlexibleInt?
    let liked: FlexibleInt?
    let disliked: FlexibleInt?
}

struct BangumiReviewItem: Codable, Identifiable {
    var id: Int { reviewId?.value ?? 0 }
    let reviewId: FlexibleInt?
    let articleId: FlexibleInt?
    let title: String?
    let content: String?
    let pushTimeStr: String?
    let score: FlexibleInt?
    let author: BangumiReviewAuthor?
    let stat: BangumiReviewStat?

    enum CodingKeys: String, CodingKey {
        case title, content, score, author, stat
        case reviewId = "review_id"
        case articleId = "article_id"
        case pushTimeStr = "push_time_str"
    }
}

struct BangumiReviewListData: Codable {
    let list: [BangumiReviewItem]?
    let next: String?
    let count: FlexibleInt?
    let total: FlexibleInt?
}

struct BangumiReviewPage {
    let items: [BangumiReviewItem]
    let next: String
    let count: Int?
    let hasMore: Bool
}
