import Foundation

/// 上游 video/ui/components/CommentCascadingContent.kt 的 Swift 对照：评论层叠菜单转场（近乎临界阻尼展开、收起更快；焦点与语义随内容切换清理）。
struct CommentCascadeSpringSpec: Equatable {
    var damping: Float
    var response: Float
}

func resolveCommentCascadeSpringSpec(expanding: Bool) -> CommentCascadeSpringSpec {
    if expanding { return CommentCascadeSpringSpec(damping: 0.99, response: 0.45) }
    return CommentCascadeSpringSpec(damping: 0.99, response: 0.30)
}

func shouldClearCascadeSemanticsDuringTransition() -> Bool { true }
func shouldClipCommentCascadeContentToBounds() -> Bool { true }