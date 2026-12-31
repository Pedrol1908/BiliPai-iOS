import Foundation

/// 上游 video/screen/VideoDetailInlineScrollRecovery.kt 的 Swift 对照：全屏退出时停止残留滚动/翻页动画并修正空闲半页错位。
struct VideoDetailInlineScrollStopPlan: Equatable {
    let stopIntroList: Bool
    let stopCommentList: Bool
    let stopPager: Bool
    let snapPagerAfterStop: Bool
}

func resolveVideoDetailInlineScrollStopPlan(introScrollInProgress: Bool, commentScrollInProgress: Bool, pagerScrollInProgress: Bool) -> VideoDetailInlineScrollStopPlan {
    VideoDetailInlineScrollStopPlan(
        stopIntroList: introScrollInProgress,
        stopCommentList: commentScrollInProgress,
        stopPager: pagerScrollInProgress,
        snapPagerAfterStop: true
    )
}

/// 仅修正空闲态的半页错位，不改变已选页码；偏移已对齐或页数无效时返回 nil。
func snapPagerToSettledPageIfMisaligned(pageCount: Int, currentPage: Int, currentPageOffsetFraction: Float) -> Int? {
    if pageCount <= 0 { return nil }
    if abs(currentPageOffsetFraction) <= 0.001 { return nil }
    return min(max(currentPage, 0), pageCount - 1)
}