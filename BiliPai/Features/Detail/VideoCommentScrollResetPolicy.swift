import Foundation

/// 上游 video/screen/VideoCommentScrollPositionEffects.kt 的 Swift 对照：评论排序切换时重置详情/横屏列表滚动位置。
struct VideoCommentScrollResetPlan: Equatable {
    let resetInlineList: Bool
    let resetLandscapeList: Bool
}

func shouldResetCommentScrollOnSortChange(previousSortMode: String?, nextSortMode: String?) -> Bool {
    previousSortMode != nextSortMode
}

func resolveVideoCommentScrollResetPlan(previousSortMode: String?, nextSortMode: String?) -> VideoCommentScrollResetPlan {
    let reset = shouldResetCommentScrollOnSortChange(previousSortMode: previousSortMode, nextSortMode: nextSortMode)
    return VideoCommentScrollResetPlan(resetInlineList: reset, resetLandscapeList: reset)
}