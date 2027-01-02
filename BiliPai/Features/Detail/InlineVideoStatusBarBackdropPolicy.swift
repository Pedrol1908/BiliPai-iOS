import Foundation

/// 上游 video/ui/overlay/InlineVideoStatusBarBackdrop.kt 的 Swift 对照：内联视频状态栏背景（模糊阈值 31、遮罩透明度、模糊幅度、裁切与颜色滤镜降级）。
struct InlineVideoStatusBarBackdropSpec: Equatable {
    var visible: Bool
    var heightPx: Float
    var blurRadiusDp: Float
    var scrimAlpha: Float
    var supportsBlur: Bool
    var appliesColorFilter: Bool
    var clipsToBounds: Bool = true
}

func resolveInlineVideoStatusBarBackdropSpec(heightPx: Float, sdkInt: Int, hasFrame: Bool, backingProgress: Float) -> InlineVideoStatusBarBackdropSpec {
    let supportsBlur = sdkInt >= 31
    let p = min(max(backingProgress, 0), 1)
    return InlineVideoStatusBarBackdropSpec(visible: heightPx > 0 && hasFrame, heightPx: max(heightPx, 0), blurRadiusDp: supportsBlur ? 20 * p : 0, scrimAlpha: 0.34 * p, supportsBlur: supportsBlur, appliesColorFilter: !supportsBlur)
}

func shouldFallbackInlineStatusBarBackdropToScrim(blurSupported: Bool) -> Bool { !blurSupported }