import Foundation

/// 上游 video/danmaku/DanmakuOverlayViewPolicy.kt 的 Swift 对照：弹幕覆盖视图策略（被动覆盖配置：不可点击/不可长按/不可聚焦/触摸模式不可聚焦、无障碍忽略、渲染器关闭触摸且触摸监听返回 false；黑边判定：FILL/STRETCH 恒不暴露，宽高任一 <=0 视为暴露，比例差 / 两者较大值 > 0.02 视为暴露；独立 Surface 判定：API <30 不启用、API>=36（Baklava）不启用、使用 Texture 视频面/Anime4K/PiP/全屏氛围光/暴露黑边/设备偏好兼容 Texture 时均不启用，其余启用；LTPO 帧率提示：暂停/隐藏/自动模式空闲返回 0 交还系统，热临界降 30f，升温档在 <=30fps 视频对齐 30f 否则 60f，正常按偏好（自动按密度与持续掉帧调整，流畅优先取最高档））。
let DANMAKU_SURFACE_MIN_SDK = 30
let DANMAKU_SURFACE_EXCLUDE_SDK = 36
let DANMAKU_LETTERBOX_RATIO_TOLERANCE: Float = 0.02
let DANMAKU_REFRESH_HZ_OFF: Float = 0
let DANMAKU_REFRESH_HZ_THERMAL_HOT: Float = 30
let DANMAKU_REFRESH_HZ_WARM_LOW_FPS: Float = 30
let DANMAKU_REFRESH_HZ_WARM_NORMAL: Float = 60
let DANMAKU_LOW_FPS_VIDEO_THRESHOLD: Float = 30

func shouldConfigurePassiveDanmakuOverlaySpec() -> (clickable: Bool, longClickable: Bool, focusable: Bool, focusableInTouchMode: Bool, rendererTouchable: Bool) {
    (false, false, false, false, false)
}

func resolveDanmakuAccessibilityModeSpec() -> String {
    "no"
}

func shouldDanmakuTouchListenerConsumeSpec() -> Bool {
    false
}

func doesDanmakuViewportExposeLetterboxSpec(viewportWidth: Int, viewportHeight: Int, videoWidth: Int, videoHeight: Int, aspectRatioKind: String) -> Bool {
    if aspectRatioKind == "FILL" || aspectRatioKind == "STRETCH" { return false }
    if viewportWidth <= 0 || viewportHeight <= 0 { return true }
    if videoWidth <= 0 || videoHeight <= 0 { return true }
    let viewportRatio = Float(viewportWidth) / Float(viewportHeight)
    let videoRatio = Float(videoWidth) / Float(videoHeight)
    let maxRatio = max(viewportRatio, videoRatio)
    return abs(viewportRatio - videoRatio) / maxRatio > DANMAKU_LETTERBOX_RATIO_TOLERANCE
}

func shouldUseIndependentDanmakuSurfaceSpec(sdkInt: Int, useTextureVideoSurface: Bool, anime4kActive: Bool, isInPipMode: Bool, preferCompatibleTextureSurface: Bool, fullscreenAmbientGlowEnabled: Bool, exposesLetterboxOutsideVideo: Bool) -> Bool {
    if sdkInt < DANMAKU_SURFACE_MIN_SDK { return false }
    if sdkInt >= DANMAKU_SURFACE_EXCLUDE_SDK { return false }
    if useTextureVideoSurface || anime4kActive || isInPipMode { return false }
    if fullscreenAmbientGlowEnabled || exposesLetterboxOutsideVideo { return false }
    if preferCompatibleTextureSurface { return false }
    return true
}

func resolveDanmakuRefreshRateHzSpec(paused: Bool, hidden: Bool, thermalHot: Bool, thermalWarm: Bool, videoFps: Float, autoIdle: Bool, preference: String) -> Float {
    if paused || hidden { return DANMAKU_REFRESH_HZ_OFF }
    if thermalHot { return DANMAKU_REFRESH_HZ_THERMAL_HOT }
    if thermalWarm {
        return videoFps <= DANMAKU_LOW_FPS_VIDEO_THRESHOLD ? DANMAKU_REFRESH_HZ_WARM_LOW_FPS : DANMAKU_REFRESH_HZ_WARM_NORMAL
    }
    if preference == "AUTO" && autoIdle { return DANMAKU_REFRESH_HZ_OFF }
    if preference == "SMOOTH" { return DANMAKU_REFRESH_HZ_WARM_NORMAL }
    return DANMAKU_REFRESH_HZ_WARM_NORMAL
}

func shouldLockDanmakuRefreshRateSpec(requestedHz: Float) -> Bool {
    requestedHz > 0
}

func shouldConfigureDanmakuOverlayOnSdkSpec(sdkInt: Int) -> Bool {
    sdkInt >= DANMAKU_SURFACE_MIN_SDK
}

func shouldUseWindowLayerDanmakuViewSpec(sdkInt: Int) -> Bool {
    sdkInt >= DANMAKU_SURFACE_EXCLUDE_SDK
}

func resolveDanmakuSurfaceKindSpec(shouldUseIndependent: Bool, prefersTextureSurface: Bool) -> String {
    if !shouldUseIndependent { return prefersTextureSurface ? "textureView" : "danmakuView" }
    return "danmakuSurfaceView"
}

func shouldSuppressDanmakuRenderInPipSpec(isInPipMode: Bool) -> Bool {
    isInPipMode
}

func shouldAllowDanmakuRenderWhenHiddenSpec(hidden: Bool) -> Bool {
    !hidden
}

func resolveDanmakuAutoModeRefreshCapSpec(thermalHot: Bool) -> Float {
    thermalHot ? DANMAKU_REFRESH_HZ_THERMAL_HOT : DANMAKU_REFRESH_HZ_WARM_NORMAL
}

func shouldUseCompatibleTextureSurfaceSpec(prefersCompatibleTextureSurface: Bool) -> Bool {
    prefersCompatibleTextureSurface
}

func resolveDanmakuViewportAspectDiffSpec(viewportWidth: Int, viewportHeight: Int, videoWidth: Int, videoHeight: Int) -> Float? {
    guard viewportWidth > 0, viewportHeight > 0, videoWidth > 0, videoHeight > 0 else { return nil }
    let a = Float(viewportWidth) / Float(viewportHeight)
    let b = Float(videoWidth) / Float(videoHeight)
    return abs(a - b) / max(a, b)
}

func shouldDisableDanmakuTouchableRendererSpec() -> Bool {
    true
}

func shouldConsumeDanmakuTapInComposeSpec() -> Bool {
    true
}

func resolveDanmakuLtpoHintKeySpec(sdkInt: Int) -> String {
    sdkInt >= DANMAKU_SURFACE_MIN_SDK ? "surfaceFrameRate" : "windowFrameRate"
}

func shouldAnimateDanmakuOverlaySpec(runtimeVisualAllowed: Bool) -> Bool {
    runtimeVisualAllowed
}