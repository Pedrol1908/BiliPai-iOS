import Foundation

/// 上游 video/screen/VideoDetailPlayerTransitionHost.kt 的 Swift 对照：详情播放器连续转场（16dp 视口宽度量化、退出横屏 GPU 帧缩放 1..1.24 与 0.18 控件淡出、内联高度取 min）。
let VIEWPORT_WIDTH_OVERRIDE_QUANTIZE_STEP_DP: Float = 16

struct ContinuousPlayerCollapseLayerFrameSpec: Equatable {
    var scale: Float
    var translationYPx: Float
    var chromeAlpha: Float
    var backdropAlpha: Float

    static let identity = ContinuousPlayerCollapseLayerFrameSpec(scale: 1, translationYPx: 0, chromeAlpha: 1, backdropAlpha: 0)
}

func resolveContinuousPlayerCollapseLayerFrame(progress: Float, inlineHeightPx: Float, fullscreenHeightPx: Float, reducedMotion: Bool, surfaceTransformSupported: Bool) -> ContinuousPlayerCollapseLayerFrameSpec {
    let p = min(max(progress, 0), 1)
    if reducedMotion || !surfaceTransformSupported || p <= 0.001 || inlineHeightPx <= 1 || fullscreenHeightPx <= inlineHeightPx + 1 {
        return .identity
    }
    let startTranslationY = max((fullscreenHeightPx - inlineHeightPx) * 0.5, 0)
    let startScale = min(max(1 + (fullscreenHeightPx / inlineHeightPx - 1) * 0.14, 1), 1.24)
    return ContinuousPlayerCollapseLayerFrameSpec(scale: 1 + (startScale - 1) * p, translationYPx: startTranslationY * p, chromeAlpha: min(max((1 - p - 0.18) / 0.82, 0), 1), backdropAlpha: p)
}

func quantizeViewportWidthOverrideDp(_ widthDp: Float) -> Float {
    (widthDp / VIEWPORT_WIDTH_OVERRIDE_QUANTIZE_STEP_DP).rounded() * VIEWPORT_WIDTH_OVERRIDE_QUANTIZE_STEP_DP
}

func resolveContinuousPlayerInlineHeightPx(layoutWidthPx: Int, preferLayoutWidthInline: Bool, callerInlineHeightPx: Int, inlineTopInsetPx: Int, videoAspectRatio: Float) -> Int {
    let caller = max(callerInlineHeightPx, 0)
    if !preferLayoutWidthInline { return max(caller, 1) }
    let aspect = videoAspectRatio > 0 ? videoAspectRatio : 16.0 / 9.0
    let expanded = Int(Float(layoutWidthPx) / aspect) + max(inlineTopInsetPx, 0)
    return max(min(expanded, caller), 1)
}