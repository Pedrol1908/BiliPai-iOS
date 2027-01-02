import Foundation

/// 上游 video/ui/pager/PortraitCommentSheet.kt 的 Swift 对照：竖屏评论 Sheet 可见性（active 门控、评论面板与楼中楼可见性合并、宿主主面板显示）。
struct PortraitCommentSheetPolicyVisibility: Equatable {
    var commentSheetVisible: Bool
    var subReplyVisible: Bool
    var hostMainSheetVisible: Bool
}

func resolvePortraitCommentSheetVisibility(active: Bool, commentSheetVisible: Bool, subReplyVisible: Bool) -> PortraitCommentSheetPolicyVisibility? {
    if !active { return nil }
    return PortraitCommentSheetPolicyVisibility(commentSheetVisible: commentSheetVisible, subReplyVisible: subReplyVisible, hostMainSheetVisible: commentSheetVisible && !subReplyVisible)
}

func resolvePortraitCommentHostMainSheetVisible(commentSheetVisible: Bool, subReplyVisible: Bool) -> Bool {
    commentSheetVisible && !subReplyVisible
}

func shouldMountPortraitCommentSheet(active: Bool) -> Bool { active }