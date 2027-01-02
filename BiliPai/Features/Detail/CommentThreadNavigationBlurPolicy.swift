import Foundation

/// 上游 video/ui/components/CommentThreadNavigationBlur.kt 的 Swift 对照：楼中楼导航返回只模糊被覆盖的评论内容，不模糊前景线程/控件。
let COMMENT_THREAD_SCRIM_ALPHA_DARK: Float = 0.22
let COMMENT_THREAD_SCRIM_ALPHA_LIGHT: Float = 0.12

struct CommentThreadNavigationBlurFrame: Equatable {
    var progress: Float
    var scrimAlpha: Float
    var isLightBackground: Bool
    var fineRadiusSteps: Bool = true
    var blursForeground: Bool = false
}

func resolveCommentThreadNavigationBlurFrame(progress: Float, isDarkTheme: Bool, smoothBlurEnabled: Bool = true) -> CommentThreadNavigationBlurFrame {
    let clamped = min(max(progress, 0), 1)
    let maxScrim = isDarkTheme ? COMMENT_THREAD_SCRIM_ALPHA_DARK : COMMENT_THREAD_SCRIM_ALPHA_LIGHT
    return CommentThreadNavigationBlurFrame(progress: clamped, scrimAlpha: maxScrim * clamped, isLightBackground: !isDarkTheme, fineRadiusSteps: smoothBlurEnabled)
}

func commentThreadNavigationBlurScrimAlpha(isDarkTheme: Bool, progress: Float) -> Float {
    let clamped = min(max(progress, 0), 1)
    return (isDarkTheme ? COMMENT_THREAD_SCRIM_ALPHA_DARK : COMMENT_THREAD_SCRIM_ALPHA_LIGHT) * clamped
}