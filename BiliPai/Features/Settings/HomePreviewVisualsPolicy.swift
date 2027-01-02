import Foundation

/// 上游 settings/HomePreviewVisuals.kt 的 Swift 对照：首页预览视觉（壁纸模糊/压暗、省流降级、卡片形状与宽度档位映射）。
struct HomePreviewVisualsSpec: Equatable {
    var wallpaperEnabled: Bool
    var blurDp: Float
    var dimPercent: Int
    var dataSaverReducesBlur: Bool
    var cardCornerDp: Float
    var previewWidthDp: Float
}

func resolveHomePreviewVisualsSpec(wallpaperEnabled: Bool, blurDp: Float, dimPercent: Int, dataSaverEnabled: Bool, cardCornerDp: Float, previewWidthDp: Float) -> HomePreviewVisualsSpec {
    let effectiveBlur = dataSaverEnabled && wallpaperEnabled ? min(blurDp, 12) : max(blurDp, 0)
    return HomePreviewVisualsSpec(wallpaperEnabled: wallpaperEnabled, blurDp: effectiveBlur, dimPercent: min(max(dimPercent, 0), 80), dataSaverReducesBlur: dataSaverEnabled, cardCornerDp: max(cardCornerDp, 0), previewWidthDp: max(previewWidthDp, 0))
}

func shouldRenderHomePreviewWallpaper(wallpaperEnabled: Bool, hasWallpaperUri: Bool) -> Bool { wallpaperEnabled && hasWallpaperUri }