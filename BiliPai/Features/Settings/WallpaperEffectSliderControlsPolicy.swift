import Foundation

/// 上游 settings/WallpaperEffectSliderControls.kt 的 Swift 对照：壁纸模糊度与压暗滑杆（拖动只更新上层预览草稿、松手保存、范围钳制与恢复默认）。
let MAX_HOME_WALLPAPER_BLUR_DP: Float = 48
let MAX_HOME_WALLPAPER_DIM_PERCENT: Int = 80

struct WallpaperEffectSliderControlsSpec: Equatable {
    var blurDp: Float
    var dimPercent: Int
    var effectMode: String
    var isDragging: Bool
    var canReset: Bool
}

func resolveWallpaperEffectBlur(_ raw: Float) -> Float { min(max(raw.isFinite ? raw : 0, 0), MAX_HOME_WALLPAPER_BLUR_DP) }
func resolveWallpaperEffectDimPercent(_ raw: Int) -> Int { min(max(raw, 0), MAX_HOME_WALLPAPER_DIM_PERCENT) }

func resolveWallpaperEffectSliderControlsSpec(blurDp: Float, dimPercent: Int, mode: String, isDragging: Bool, defaultsBlurDp: Float = 0, defaultsDimPercent: Int = 0) -> WallpaperEffectSliderControlsSpec {
    let blur = resolveWallpaperEffectBlur(blurDp)
    let dim = resolveWallpaperEffectDimPercent(dimPercent)
    return WallpaperEffectSliderControlsSpec(blurDp: blur, dimPercent: dim, effectMode: mode, isDragging: isDragging, canReset: blur != defaultsBlurDp || dim != defaultsDimPercent)
}

func shouldCommitWallpaperEffectOnlyOnRelease() -> Bool { true }
func shouldPreviewWallpaperEffectWhileDragging() -> Bool { true }