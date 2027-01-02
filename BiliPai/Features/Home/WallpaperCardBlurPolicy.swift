import Foundation

/// 上游 home/components/cards/WallpaperCardBlur.kt 的 Swift 对照：壁纸卡片背景模糊（0.5 采样缩放、36dp 半径、根坐标对齐、裁切卡片范围与图层复用）。
let WALLPAPER_BLUR_SAMPLE_SCALE: Float = 0.5
let WALLPAPER_BLUR_RADIUS_DP: Float = 36

struct WallpaperCardBlurSpec: Equatable {
    var sampleScale: Float = WALLPAPER_BLUR_SAMPLE_SCALE
    var blurRadiusDp: Float = WALLPAPER_BLUR_RADIUS_DP
    var sampleWidthPx: Int
    var sampleHeightPx: Int
    var clipsToCardBounds: Bool = true
    var alignsToRootCoordinates: Bool = true
}

func resolveWallpaperCardBlurSpec(cardWidthPx: Int, cardHeightPx: Int) -> WallpaperCardBlurSpec {
    let w = max(cardWidthPx, 0)
    let h = max(cardHeightPx, 0)
    return WallpaperCardBlurSpec(sampleWidthPx: Int((Float(w) * WALLPAPER_BLUR_SAMPLE_SCALE).rounded()), sampleHeightPx: Int((Float(h) * WALLPAPER_BLUR_SAMPLE_SCALE).rounded()))
}

func shouldReuseWallpaperBlurLayer(layerAttached: Bool) -> Bool { layerAttached }
func resolveWallpaperBlurDownscaleFactor() -> Float { WALLPAPER_BLUR_SAMPLE_SCALE }