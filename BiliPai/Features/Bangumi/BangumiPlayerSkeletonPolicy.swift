import Foundation

/// 上游 bangumi/ui/player/BangumiPlayerSkeleton.kt 的 Swift 对照：番剧播放页加载骨架（静态占位；评论模式含 Comments/CommentOverlay；禁用滚动、清语义、16dp 边距 20dp 间距）。
struct BangumiPlayerSkeletonSpec: Equatable {
    var contentMode: String
    var isCourse: Bool
    var isLargeScreenLayout: Bool
    var showsComments: Bool
    var tabRowCount: Int
    var contentPaddingDp: Float = 16
    var verticalSpacingDp: Float = 20
    var userScrollEnabled: Bool = false
    var usesStaticSkeletonColor: Bool = true
    var clearsSemantics: Bool = true
}

func resolveBangumiPlayerSkeletonSpec(contentMode: String, isCourse: Bool, isLargeScreenLayout: Bool) -> BangumiPlayerSkeletonSpec {
    let showsComments = contentMode == "Comments" || contentMode == "CommentOverlay"
    let tabRowCount = contentMode == "Tabs" ? 2 : (contentMode == "Comments" ? 1 : 0)
    return BangumiPlayerSkeletonSpec(contentMode: contentMode, isCourse: isCourse, isLargeScreenLayout: isLargeScreenLayout, showsComments: showsComments, tabRowCount: tabRowCount)
}

func shouldAnimateBangumiPlayerSkeleton() -> Bool { false }