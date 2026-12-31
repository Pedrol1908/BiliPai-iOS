import Foundation

/// 上游 video/ui/components/CommentContentReveal.kt 的 Swift 对照：评论内联展开的初始可见性（首次不播放动画）与 Miuix/MD3/减弱动效分支。
enum CommentContentRevealTransition: Equatable {
    case fadeOnly
    case miuixExpand
    case materialExpand
}

func resolveCommentContentRevealInitialVisible(visible: Bool, animateInitialAppearance: Bool, reducedMotion: Bool) -> Bool {
    visible && (!animateInitialAppearance || reducedMotion)
}

func resolveCommentContentRevealTransition(reducedMotion: Bool, isMiuixStyle: Bool) -> CommentContentRevealTransition {
    if reducedMotion { return .fadeOnly }
    return isMiuixStyle ? .miuixExpand : .materialExpand
}