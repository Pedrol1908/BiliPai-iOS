import Foundation

/// 上游 dynamic/components/DynamicSubReplyPreviewHost.kt 的 Swift 对照：动态楼中楼预览宿主（按回复状态展示、置顶回复标记、当前账号可删、被覆盖模糊进度透传）。
struct DynamicSubReplyPreviewSpec: Equatable {
    var visible: Bool
    var replyCount: Int
    var pinnedReplyIds: [Int64]
    var canDeleteAny: Bool
    var coveredBlurProgress: Float
    var isLoadingMore: Bool
}

func resolveDynamicSubReplyPreviewSpec(visible: Bool, replyCount: Int, pinnedReplyIds: [Int64], currentMid: Int64, authorMids: [Int64], coveredBlurProgress: Float, isLoadingMore: Bool) -> DynamicSubReplyPreviewSpec {
    let clamped = min(max(coveredBlurProgress, 0), 1)
    let canDelete = currentMid > 0 && authorMids.contains(currentMid)
    return DynamicSubReplyPreviewSpec(visible: visible, replyCount: max(replyCount, 0), pinnedReplyIds: pinnedReplyIds, canDeleteAny: canDelete, coveredBlurProgress: clamped, isLoadingMore: isLoadingMore)
}

func resolveDynamicSubReplyPinnedReactionIds(pinnedReplyIds: [Int64]) -> [Int64] { pinnedReplyIds }
func shouldShowDynamicSubReplyPreviewEmptyState(visible: Bool, replyCount: Int) -> Bool { visible && replyCount == 0 }