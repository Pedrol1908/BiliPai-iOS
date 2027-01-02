import Foundation

/// 上游 video/screen/PortraitInWindowFullscreenMotion.kt 的 Swift 对照：竖屏窗内全屏转场（12dp 圆角、进/退场缩放、黑底/控件淡入曲线与宿主启用条件）。
let PORTRAIT_FULLSCREEN_CORNER_DP: Float = 12

enum PortraitFullscreenMorphDirectionSpec: String, Equatable { case none = "NONE", entering = "ENTERING", exiting = "EXITING" }
enum PortraitFullscreenLayerPhaseSpec: String, Equatable { case identity = "IDENTITY", start = "START", animated = "ANIMATED" }

struct PortraitFullscreenLayerFrameSpec: Equatable {
    var translationXPx: Float
    var translationYPx: Float
    var scaleX: Float
    var scaleY: Float
    var cornerRadiusDp: Float
    var clips: Bool

    static let identity = PortraitFullscreenLayerFrameSpec(translationXPx: 0, translationYPx: 0, scaleX: 1, scaleY: 1, cornerRadiusDp: 0, clips: false)
}

func resolvePortraitFullscreenExitBackdropAlpha(direction: PortraitFullscreenMorphDirectionSpec, progress: Float, reducedMotion: Bool) -> Float {
    if reducedMotion || direction != .exiting { return 0 }
    return min(max(1 - min(max(progress, 0), 1), 0), 1)
}

func resolvePortraitFullscreenEnterChromeAlpha(direction: PortraitFullscreenMorphDirectionSpec, progress: Float, reducedMotion: Bool) -> Float {
    if reducedMotion || direction != .entering { return 1 }
    let p = min(max(progress, 0), 1)
    return min(max((p - 0.3) / 0.7, 0), 1)
}

func resolvePortraitFullscreenExitChromeAlpha(direction: PortraitFullscreenMorphDirectionSpec, progress: Float, reducedMotion: Bool) -> Float {
    if reducedMotion || direction != .exiting { return 1 }
    let p = min(max(progress, 0), 1)
    return min(max((p - 0.2) / 0.8, 0), 1)
}

func shouldEnablePortraitInWindowFullscreenHost(portraitExperienceEnabled: Bool, useTabletLayout: Bool, useSharedPortraitPlayer: Bool, isInPipMode: Bool, isLandscapeFullscreen: Bool) -> Bool {
    portraitExperienceEnabled && !useTabletLayout && useSharedPortraitPlayer && !isInPipMode && !isLandscapeFullscreen
}

func shouldAnimatePortraitInWindowFullscreen(enabled: Bool, previousPortraitFullscreen: Bool?, isPortraitFullscreen: Bool, reducedMotion: Bool, surfaceTransformSupported: Bool, hasInlineBounds: Bool, inlineWidth: Float, inlineHeight: Float, rootWidth: Float, rootHeight: Float) -> Bool {
    enabled && previousPortraitFullscreen != nil && previousPortraitFullscreen != isPortraitFullscreen && !reducedMotion && surfaceTransformSupported && hasInlineBounds && inlineWidth > 1 && inlineHeight > 1 && rootWidth > 1 && rootHeight > 1
}

func resolvePortraitFullscreenLayerPhase(transitionEnabled: Bool, surfaceTransformSupported: Bool, reducedMotion: Bool, previousPortraitFullscreen: Bool?, direction: PortraitFullscreenMorphDirectionSpec, targetPortraitFullscreen: Bool) -> PortraitFullscreenLayerPhaseSpec {
    if !transitionEnabled || !surfaceTransformSupported || reducedMotion { return .identity }
    if previousPortraitFullscreen != nil && previousPortraitFullscreen != targetPortraitFullscreen { return .start }
    let target: PortraitFullscreenMorphDirectionSpec = targetPortraitFullscreen ? .entering : .exiting
    return direction == target ? .animated : .identity
}