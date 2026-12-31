import Foundation

/// 上游 dynamic/DynamicWallpaperPolicy.kt 的 Swift 对照：动态页/列表壁纸保护色（亮度带范围、侧栏/玻璃最小遮罩、页面底图透明度）。
struct DynamicWallpaperLuminanceBand: Equatable {
    let low: Double
    let high: Double
}

struct DynamicWallpaperReadabilityProfile: Equatable {
    let bands: [DynamicWallpaperLuminanceBand]
}

/// 视频壁纸已由页面底层保护，列表不再叠加第二层遮罩；页面底图在根容器持有动态壁纸时用 24% 背景色。
func resolveDynamicPageBackgroundAlpha(rootOwnsMovingWallpaper: Bool) -> Double {
    rootOwnsMovingWallpaper ? 0.24 : 1.0
}

func shouldApplyDynamicFeedBackgroundOverlay(rootOwnsMovingWallpaper: Bool) -> Bool {
    !rootOwnsMovingWallpaper
}

/// 按表面亮度选择浅色/深色保护透明度并叠到 surface 上。
func resolveGlobalWallpaperProtectiveColor(surface: AppRGBA, lightAlpha: Double, darkAlpha: Double) -> AppRGBA {
    surface.withAlpha(surface.luminance < 0.5 ? darkAlpha : lightAlpha)
}

/// 基于文字与表面当前对比度、亮度带跨度估算额外保护透明度（对比度不足时最多提升到 0.9）。
func resolveDynamicWallpaperProtectionAlpha(range: DynamicWallpaperLuminanceBand, surface: AppRGBA, text: AppRGBA) -> Double {
    let contrast = surface.contrastRatio(with: text)
    if contrast >= 4.5 { return 0 }
    let span = min(max(range.high - range.low, 0), 1)
    let deficit = (4.5 - contrast) / 4.5
    return min(0.9, max(deficit * (0.5 + span * 0.5), 0))
}

/// 列表共享整张壁纸的亮度范围，滚动时不对每张卡片重新采样。
func resolveDynamicWallpaperColor(surface: AppRGBA, text: AppRGBA, profile: DynamicWallpaperReadabilityProfile?, glass: Bool, sidebar: Bool = false) -> AppRGBA {
    let bands = profile?.bands ?? []
    let range = DynamicWallpaperLuminanceBand(low: bands.map { $0.low }.min() ?? 0, high: bands.map { $0.high }.max() ?? 1)
    let minimum: AppRGBA
    if sidebar {
        minimum = resolveGlobalWallpaperProtectiveColor(surface: surface, lightAlpha: 0.36, darkAlpha: 0.30)
    } else if glass {
        minimum = resolveGlobalWallpaperProtectiveColor(surface: surface, lightAlpha: 0.55, darkAlpha: 0.48)
    } else {
        minimum = resolveGlobalWallpaperProtectiveColor(surface: surface, lightAlpha: 0.64, darkAlpha: 0.60)
    }
    let protection = resolveDynamicWallpaperProtectionAlpha(range: range, surface: surface, text: text)
    return surface.withAlpha(max(minimum.alpha, protection))
}