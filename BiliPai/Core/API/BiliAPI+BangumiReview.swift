import Foundation

extension BiliAPI {
    /// 番剧点评列表（上游 getBangumiShortReviews / getBangumiLongReviews；type: short / long）
    func bangumiReviews(mediaID: Int, type: String = "short", cursor: String = "", sort: Int = 0, pageSize: Int = 20) async throws -> BangumiReviewPage {
        let path = type == "long" ? "/pgc/review/long/list" : "/pgc/review/short/list"
        let data: BangumiReviewListData = try await transport.request(path, params: [
            ("media_id", "\(mediaID)"), ("ps", "\(pageSize)"), ("sort", "\(sort)"),
            ("cursor", cursor), ("web_location", "666.19")
        ])
        let items = data.list ?? []
        let next = data.next ?? ""
        let count = data.count?.value ?? data.total?.value
        let hasMore = !items.isEmpty && !next.isEmpty && next != cursor
        return BangumiReviewPage(items: items, next: next, count: count, hasMore: hasMore)
    }

    /// 点赞番剧点评（上游 likeBangumiReview / pgc/review/action/like）
    @discardableResult
    func likeBangumiReview(mediaID: Int, reviewID: Int) async throws -> EmptyPayload {
        try await transport.postForm("/pgc/review/action/like", params: [
            ("media_id", "\(mediaID)"), ("review_type", "2"), ("review_id", "\(reviewID)"),
            ("csrf", vault.cookies["bili_jct"] ?? "")
        ])
    }

    /// 踩番剧点评（上游 dislikeBangumiReview / pgc/review/action/dislike）
    @discardableResult
    func dislikeBangumiReview(mediaID: Int, reviewID: Int) async throws -> EmptyPayload {
        try await transport.postForm("/pgc/review/action/dislike", params: [
            ("media_id", "\(mediaID)"), ("review_type", "2"), ("review_id", "\(reviewID)"),
            ("csrf", vault.cookies["bili_jct"] ?? "")
        ])
    }

    /// 发布短评（上游 postBangumiShortReview / pgc/review/short/post，score 限制 2–10）
    @discardableResult
    func postBangumiShortReview(mediaID: Int, score: Int, content: String, shareFeed: Bool = false) async throws -> EmptyPayload {
        let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
        return try await transport.postForm("/pgc/review/short/post", params: [
            ("media_id", "\(mediaID)"), ("score", "\(min(max(score, 2), 10))"),
            ("content", trimmed), ("share_feed", shareFeed ? "1" : "0"),
            ("csrf", vault.cookies["bili_jct"] ?? "")
        ])
    }

    /// 修改短评（上游 modifyBangumiShortReview / pgc/review/short/modify）
    @discardableResult
    func modifyBangumiShortReview(mediaID: Int, reviewID: Int, score: Int, content: String) async throws -> EmptyPayload {
        let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
        return try await transport.postForm("/pgc/review/short/modify", params: [
            ("media_id", "\(mediaID)"), ("review_id", "\(reviewID)"),
            ("score", "\(min(max(score, 2), 10))"), ("content", trimmed),
            ("csrf", vault.cookies["bili_jct"] ?? "")
        ])
    }

    /// 删除短评（上游 deleteBangumiShortReview / pgc/review/short/del）
    @discardableResult
    func deleteBangumiShortReview(mediaID: Int, reviewID: Int) async throws -> EmptyPayload {
        try await transport.postForm("/pgc/review/short/del", params: [
            ("media_id", "\(mediaID)"), ("review_id", "\(reviewID)"),
            ("csrf", vault.cookies["bili_jct"] ?? "")
        ])
    }
}
