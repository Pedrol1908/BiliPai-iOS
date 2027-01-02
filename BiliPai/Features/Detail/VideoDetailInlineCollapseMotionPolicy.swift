import Foundation

/// 上游 video/screen/VideoDetailInlineCollapseMotion.kt 的 Swift 对照：详情内联播放器折叠高度（折叠进度、顶部安全区、剧场模式舞台高度、共享返回展开）。
struct VideoDetailInlineCollapseMotionSpec: Equatable {
    var collapseProgress: Float
    var viewportHeightDp: Float
    var topInsetDp: Float
    var theaterStageHeightDp: Float?
    var expandsForSharedReturn: Bool
}

func resolveVideoDetailInlineCollapseMotionSpec(collapseProgress: Float, viewportHeightDp: Float, topInsetDp: Float, theaterActive: Bool, windowHeightDp: Float, expandForSharedReturn: Bool) -> VideoDetailInlineCollapseMotionSpec {
    let progress = min(max(collapseProgress, 0), 1)
    let viewport = max(viewportHeightDp, 0)
    let theater: Float? = theaterActive ? max(windowHeightDp * 9.0 / 16.0, 0) : nil
    return VideoDetailInlineCollapseMotionSpec(collapseProgress: progress, viewportHeightDp: viewport, topInsetDp: max(topInsetDp, 0), theaterStageHeightDp: theater, expandsForSharedReturn: expandForSharedReturn)
}

func resolvePhoneInlinePlayerHeight(viewportHeightDp: Float, topInsetDp: Float, collapsed: Bool, expandForSharedReturn: Bool) -> Float {
    if expandForSharedReturn { return max(viewportHeightDp + max(topInsetDp, 0), 0) }
    if collapsed { return 0 }
    return max(viewportHeightDp, 0)
}