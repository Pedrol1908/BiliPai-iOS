import Foundation

/// 上游 video/ui/components/CommentThreadDrag.kt 的 Swift 对照：楼中楼面板拖动关闭（位移/高度阈值、速度判定、静止回弹 epsilon 0.5px、嵌套滚动交接）。
let COMMENT_THREAD_REST_EPSILON_PX: Float = 0.5

func shouldDismissCommentThreadByDrag(offsetPx: Float, heightPx: Float) -> Bool {
    guard heightPx > 0 else { return false }
    return offsetPx / heightPx >= 0.25
}

func shouldDismissCommentThreadByFling(offsetPx: Float, velocityPx: Float) -> Bool {
    offsetPx > 0 && velocityPx >= 900
}

func resolveCommentThreadRestOffset(offsetPx: Float, heightPx: Float) -> Float {
    if abs(offsetPx) <= COMMENT_THREAD_REST_EPSILON_PX { return 0 }
    if shouldDismissCommentThreadByDrag(offsetPx: offsetPx, heightPx: heightPx) { return heightPx }
    return 0
}

func shouldConsumeCommentThreadDragUpward(offsetPx: Float) -> Bool { offsetPx > 0 }