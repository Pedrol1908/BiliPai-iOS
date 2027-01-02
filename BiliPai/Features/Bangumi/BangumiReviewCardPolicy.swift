import Foundation

/// 上游 bangumi/BangumiReviewCard.kt 的 Swift 对照：番剧剧评卡（星级填充/描边、赞踩选中态、剧透折叠与展开、可选中文本与长按复制）。
struct BangumiReviewCardSpec: Equatable {
    var reviewId: Int64
    var userName: String
    var rating: Int
    var filledStarCount: Int
    var mentionedLike: Bool
    var mentionedDislike: Bool
    var contentHiddenAsSpoiler: Bool
    var canExpandSpoiler: Bool
    var selectableText: Bool = true
}

func resolveBangumiReviewCardSpec(reviewId: Int64, userName: String, rating: Int, liked: Bool, disliked: Bool, isSpoiler: Bool, expanded: Bool) -> BangumiReviewCardSpec {
    let stars = min(max(rating, 0), 10)
    return BangumiReviewCardSpec(reviewId: reviewId, userName: userName, rating: stars, filledStarCount: stars / 2, mentionedLike: liked, mentionedDislike: disliked, contentHiddenAsSpoiler: isSpoiler && !expanded, canExpandSpoiler: isSpoiler && !expanded, selectableText: !isSpoiler || expanded)
}

func formatBangumiReviewCount(_ count: Int) -> String {
    if count >= 10000 { return String(format: "%.1f万", Double(count) / 10000) }
    return "\(max(count, 0))"
}