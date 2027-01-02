import Foundation

/// 上游 video/screen/VideoDetailEntryHost.kt 的 Swift 对照：详情入场宿主（状态栏与刘海安全区、封面入场位移/缩放、共享转场与全屏切换门控）。
struct VideoDetailEntryHostSpec: Equatable {
    var usesStatusBarIgnoringVisibilityInset: Bool = true
    var appliesDisplayCutoutInset: Bool = true
    var coverOffsetYDp: Float
    var coverScale: Float
    var sharesElementTransition: Bool
    var canEnterFullscreen: Bool
}

func resolveVideoDetailEntryHostSpec(statusBarHeightDp: Float, cutoutHeightDp: Float, entryProgress: Float, sharesElementTransition: Bool, videoReady: Bool) -> VideoDetailEntryHostSpec {
    let p = min(max(entryProgress, 0), 1)
    return VideoDetailEntryHostSpec(coverOffsetYDp: max(statusBarHeightDp, cutoutHeightDp) * (1 - p), coverScale: 0.85 + 0.15 * p, sharesElementTransition: sharesElementTransition, canEnterFullscreen: videoReady)
}

func shouldApplyDetailCutoutPadding(hasCutout: Bool) -> Bool { hasCutout }