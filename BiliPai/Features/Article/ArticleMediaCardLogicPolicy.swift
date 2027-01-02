import Foundation

/// 上游 article/ArticleMediaCard.kt 的 Swift 对照：文章媒体卡（列间距 8dp、点击优先级：不可用卡→投票→打开 jumpUrl→无动作、仅预览比例存在时应用 aspectRatio、不可用弹窗状态）。
let ARTICLE_MEDIA_CARD_COLUMN_SPACING_DP: Float = 8
let ARTICLE_EMPTY_LINK_CARD_TYPE = "LINK_CARD_TYPE_ITEM_NULL"

func resolveArticleMediaCardTapActionSpec(cardType: String, voteId: Int64?, jumpUrl: String) -> String {
    if cardType == ARTICLE_EMPTY_LINK_CARD_TYPE { return "UNAVAILABLE" }
    if voteId != nil { return "VOTE" }
    if !jumpUrl.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return "OPEN_URL" }
    return "NONE"
}

func shouldApplyArticleMediaCardAspectRatioSpec(hasRatio: Bool) -> Bool {
    hasRatio
}