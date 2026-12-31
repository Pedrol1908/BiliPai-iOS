import Foundation

/// 上游 VideoCommentHeaderScroll.kt 的 Swift 对照：评论浮动标题可见高度与标题淡出滚动进度计算。
func visibleCommentHeaderHeightPx(fullHeightPx: Int, firstItemIndex: Int, firstItemOffsetPx: Int) -> Int {
    if firstItemIndex > 0 { return 0 }
    return max(fullHeightPx - max(firstItemOffsetPx, 0), 0)
}

func commentTitleScrollProgress(firstVisibleItemIndex: Int, firstVisibleItemScrollOffset: Int, headerHeightPx: Float) -> Float {
    if headerHeightPx <= 0 { return 0 }
    if firstVisibleItemIndex > 0 { return 1 }
    return min(max(Float(firstVisibleItemScrollOffset) / headerHeightPx, 0), 1)
}