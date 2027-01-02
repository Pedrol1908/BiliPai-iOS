import Foundation

/// 上游 video/screen/VideoDetailScreenContent.kt 的 Swift 对照：详情屏路由 sheet 宿主组合（过渡状态帧提供者、路由动效、全屏模式、背景透明度）。
struct VideoDetailScreenContentConfig: Equatable {
    var isFullscreenMode: Bool = false
    var backgroundColorHex: UInt32 = 0xFF000000
    var backgroundAlpha: Float = 1
    var usesRouteSheetFrameProvider: Bool = true
    var hasRouteSheetMotion: Bool = true
}

func resolveVideoDetailScreenContentConfig(isFullscreenMode: Bool, backgroundColorHex: UInt32, backgroundAlpha: Float = 1) -> VideoDetailScreenContentConfig {
    VideoDetailScreenContentConfig(isFullscreenMode: isFullscreenMode, backgroundColorHex: backgroundColorHex, backgroundAlpha: min(max(backgroundAlpha, 0), 1))
}

func shouldRenderVideoDetailOverlayContent(isFullscreenMode: Bool, hasOverlayContent: Bool) -> Bool {
    _ = isFullscreenMode
    return hasOverlayContent
}