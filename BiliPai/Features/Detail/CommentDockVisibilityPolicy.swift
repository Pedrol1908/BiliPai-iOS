import Foundation

/// 上游 video/ui/components/CommentDockVisibility.kt 的 Swift 对照：评论停靠栏显隐（按滚动方向上滑隐藏/下滑或到顶显示、冷却阈值、动效降级与隐藏时清理语义）。
struct CommentDockVisibilitySpec: Equatable {
    var visible: Bool
    var translationYDp: Float
    var alpha: Float
    var clearsSemanticsWhenHidden: Bool
    var animatesTransition: Bool
}

func resolveCommentDockVisibilitySpec(visible: Bool, componentMotionEnabled: Bool, reduceMotion: Bool) -> CommentDockVisibilitySpec {
    let animates = componentMotionEnabled && !reduceMotion
    let fraction: Float = animates ? (visible ? 0 : 1) : (visible ? 0 : 1)
    return CommentDockVisibilitySpec(visible: visible, translationYDp: 24 * fraction, alpha: visible ? 1 : 0, clearsSemanticsWhenHidden: !visible, animatesTransition: animates)
}

func shouldHideCommentDockOnScroll(deltaY: Float, threshold: Float = 8) -> Bool { deltaY > max(threshold, 0) }
func shouldShowCommentDockAtTop(atTop: Bool) -> Bool { atTop }