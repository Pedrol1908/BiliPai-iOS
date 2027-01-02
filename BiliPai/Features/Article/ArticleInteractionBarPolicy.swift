import Foundation

/// 上游 article/ArticleInteractionBar.kt 的 Swift 对照：文章互动栏（4 个动作槽、评论槽位索引 2、52dp 玻璃坞高、4dp 行内边距与转发/点赞可用性）。
let ARTICLE_ACTION_SLOT_COUNT = 4
let ARTICLE_COMMENT_SLOT_INDEX = 2
let ARTICLE_GLASS_DOCK_HEIGHT_DP: Float = 52
let ARTICLE_ACTION_ROW_INSET_DP: Float = 4

struct ArticleInteractionBarSpec: Equatable {
    var slotCount: Int
    var commentSlotIndex: Int
    var glassDockHeightDp: Float
    var canRepost: Bool
    var likeEnabled: Bool
    var favoriteEnabled: Bool
    var showsDock: Bool
    var mergedOnScroll: Bool
}

func resolveArticleInteractionBarSpec(canRepost: Bool, likeEnabled: Bool, favoriteEnabled: Bool, visible: Bool, mergeOnScroll: Bool, compact: Bool) -> ArticleInteractionBarSpec {
    ArticleInteractionBarSpec(slotCount: ARTICLE_ACTION_SLOT_COUNT, commentSlotIndex: ARTICLE_COMMENT_SLOT_INDEX, glassDockHeightDp: ARTICLE_GLASS_DOCK_HEIGHT_DP, canRepost: canRepost, likeEnabled: likeEnabled, favoriteEnabled: favoriteEnabled, showsDock: visible, mergedOnScroll: mergeOnScroll && !compact)
}

func articleActionSlotIndex(isComment: Bool, slot: Int) -> Int {
    isComment ? ARTICLE_COMMENT_SLOT_INDEX : min(max(slot, 0), ARTICLE_ACTION_SLOT_COUNT - 1)
}