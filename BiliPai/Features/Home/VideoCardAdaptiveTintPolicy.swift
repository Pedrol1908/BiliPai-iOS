import Foundation

/// 上游 home/components/cards/VideoCardAdaptiveTintPolicy.kt 的 Swift 对照：封面取色区域、壁纸联动卡片着色与自适应文字颜色。
struct WallpaperPalette: Equatable {
    var topColor: AppRGBA
    var bottomColor: AppRGBA
    var dominantColor: AppRGBA
    var stops: [AppRGBA]
    var readability: DynamicWallpaperReadabilityProfile? = nil

    init(topColor: AppRGBA, bottomColor: AppRGBA, dominantColor: AppRGBA? = nil, stops: [AppRGBA]? = nil, readability: DynamicWallpaperReadabilityProfile? = nil) {
        self.topColor = topColor
        self.bottomColor = bottomColor
        self.dominantColor = dominantColor ?? topColor
        self.stops = stops ?? [topColor, bottomColor]
        self.readability = readability
    }
}

struct SamplingRegion: Equatable {
    var left: Int
    var top: Int
    var right: Int
    var bottom: Int
}

struct VideoCardAmbientDrawSpec: Equatable {
    var containerColor: AppRGBA
    var coverGlowAlpha: Float
    var borderColor: AppRGBA
}

struct VideoCardAdaptiveContentColors: Equatable {
    var titleColor: AppRGBA
    var subtitleColor: AppRGBA
    var isDarkSurface: Bool
}

/// 计算封面取色区域。代表色必须覆盖整张封面，避免字幕、边缘高光或底部渐变主导结果。
func resolveCoverBottomSamplingRegion(width: Int, height: Int) -> SamplingRegion {
    SamplingRegion(left: 0, top: 0, right: max(width, 1), bottom: max(height, 1))
}

/// 壁纸是卡片动态取色的唯一来源时，封面色只作为无壁纸时的回退。
func shouldUseCoverTintForCard(wallpaperTintEnabled: Bool, coverTint: AppRGBA?) -> Bool {
    !wallpaperTintEnabled && coverTint != nil && (coverTint?.alpha ?? 0) > 0
}

/// 壁纸随 Y 轴屏幕位置线性插值（滚动时多段平滑过渡）。
func interpolateWallpaperColor(palette: WallpaperPalette, yFraction: Float) -> AppRGBA {
    let clamped = min(max(yFraction, 0), 1)
    let stops = palette.stops
    if stops.isEmpty { return palette.topColor }
    if stops.count == 1 { return stops[0] }
    let scaled = Float(clamped) * Float(stops.count - 1)
    let index = min(max(Int(scaled), 0), stops.count - 2)
    let fraction = Double(scaled - Float(index))
    return AppRGBA.lerp(stops[index], stops[index + 1], fraction: fraction)
}

/// 单独取色（无模糊层）时接近不透明，保证读清文字；有模糊层时也保留足够下限。
func resolveWallpaperGlassAlpha(frostedGlassEnabled: Bool, isDarkTheme: Bool, isDataSaverActive: Bool = false) -> Float {
    if !frostedGlassEnabled { return 0.88 }
    if isDarkTheme { return isDataSaverActive ? 0.65 : 0.56 }
    return isDataSaverActive ? 0.70 : 0.52
}

/// 轻量版 WallpaperCardTonePolicy：保持壁纸色相并约束明度使其对标题/元数据可读。
func resolveWallpaperCardTintForCard(wallpaperColor: AppRGBA, defaultContainerColor: AppRGBA, frostedGlassEnabled: Bool, isDataSaverActive: Bool = false) -> AppRGBA {
    let dark = defaultContainerColor.luminance < 0.5
    let desiredTone = dark ? 0.16 : 0.90
    let base = wallpaperColor.withAlpha(1)
    let target = dark ? AppRGBA(red: 0.06, green: 0.06, blue: 0.07) : AppRGBA(red: 0.96, green: 0.96, blue: 0.97)
    // 保留色相：按亮度差向同色调明/暗目标混合。
    var toned = AppRGBA.lerp(base, target, fraction: abs(base.luminance - desiredTone) * 0.65)
    let white = AppRGBA.white
    for _ in 0..<6 {
        let contrastTitle = toned.contrastRatio(with: white)
        if dark || contrastTitle >= (frostedGlassEnabled ? 4.5 : 4.5) { break }
        toned = AppRGBA.lerp(toned, target, fraction: 0.35)
    }
    let alpha: Double
    if !frostedGlassEnabled { alpha = 1 }
    else if isDataSaverActive { alpha = dark ? 0.65 : 0.70 }
    else { alpha = dark ? 0.56 : 0.52 }
    return toned.withAlpha(alpha)
}

/// 综合决策卡片底部组件着色方案（兼顾壁纸联动与封面取色）。
func resolveVideoCardAmbientDrawSpec(wallpaperPalette: WallpaperPalette?, yFraction: Float, coverTint: AppRGBA?, wallpaperTintEnabled: Bool = true, isDarkTheme: Bool, defaultContainerColor: AppRGBA, defaultBorderColor: AppRGBA, isDataSaverActive: Bool = false, frostedGlassEnabled: Bool = true, dynamicTintEnabled: Bool = true, wallpaperSurfacePalette: WallpaperPalette? = nil) -> VideoCardAmbientDrawSpec {
    if !dynamicTintEnabled {
        let container = frostedGlassEnabled ? defaultContainerColor.withAlpha(isDarkTheme ? 0.38 : 0.34) : defaultContainerColor
        return VideoCardAmbientDrawSpec(containerColor: container, coverGlowAlpha: 0, borderColor: defaultBorderColor)
    }
    if !wallpaperTintEnabled && wallpaperPalette == nil && coverTint == nil {
        return VideoCardAmbientDrawSpec(containerColor: defaultContainerColor, coverGlowAlpha: 0, borderColor: defaultBorderColor)
    }
    let hasValidCoverTint = shouldUseCoverTintForCard(wallpaperTintEnabled: wallpaperTintEnabled, coverTint: coverTint)
    let glassTransparency = resolveWallpaperGlassAlpha(frostedGlassEnabled: frostedGlassEnabled, isDarkTheme: isDarkTheme, isDataSaverActive: isDataSaverActive)
    let baseColor: AppRGBA
    if wallpaperTintEnabled, let surfacePalette = wallpaperSurfacePalette {
        baseColor = interpolateWallpaperColor(palette: surfacePalette, yFraction: yFraction)
    } else if wallpaperTintEnabled, let palette = wallpaperPalette {
        let rawWallpaperColor = interpolateWallpaperColor(palette: palette, yFraction: yFraction)
        baseColor = resolveWallpaperCardTintForCard(wallpaperColor: rawWallpaperColor, defaultContainerColor: defaultContainerColor, frostedGlassEnabled: frostedGlassEnabled, isDataSaverActive: isDataSaverActive)
    } else if wallpaperTintEnabled {
        baseColor = resolveWallpaperCardTintForCard(wallpaperColor: defaultContainerColor, defaultContainerColor: defaultContainerColor, frostedGlassEnabled: frostedGlassEnabled, isDataSaverActive: isDataSaverActive)
    } else if hasValidCoverTint, let coverTint = coverTint {
        let blendFraction = isDarkTheme ? 0.85 : 0.75
        baseColor = AppRGBA.lerp(defaultContainerColor, coverTint, fraction: blendFraction).withAlpha(Double(glassTransparency))
    } else {
        baseColor = defaultContainerColor.withAlpha(Double(glassTransparency))
    }
    let glowAlpha: Float = hasValidCoverTint ? (isDarkTheme ? 0.48 : 0.38) : 0
    let finalBorderColor: AppRGBA
    if hasValidCoverTint, let coverTint = coverTint {
        let borderBlendFraction = isDarkTheme ? 0.50 : 0.40
        let borderAlpha = isDarkTheme ? 0.30 : 0.45
        let baseBorder = AppRGBA.white.withAlpha(Double(borderAlpha))
        finalBorderColor = AppRGBA.lerp(baseBorder, coverTint, fraction: Double(borderBlendFraction)).withAlpha(Double(borderAlpha))
    } else if isDarkTheme {
        finalBorderColor = AppRGBA.white.withAlpha(wallpaperTintEnabled ? 0.12 : 0.25)
    } else {
        finalBorderColor = AppRGBA.white.withAlpha(0.40)
    }
    return VideoCardAmbientDrawSpec(containerColor: baseColor, coverGlowAlpha: glowAlpha, borderColor: finalBorderColor)
}

/// 基于动态卡片表面着色与主题解析标题/元数据文字色，避免浅色主题下深色封面导致低对比。
func resolveVideoCardAdaptiveContentColors(wallpaperPalette: WallpaperPalette?, coverTint: AppRGBA?, wallpaperTintEnabled: Bool, isDarkTheme: Bool, defaultOnSurface: AppRGBA, defaultOnSurfaceVariant: AppRGBA, homeCardDynamicTintEnabled: Bool = true, wallpaperYFraction: Float = 0.5, wallpaperGlassAlpha: Float = 0, wallpaperSurfaceToned: Bool = false) -> VideoCardAdaptiveContentColors {
    if !homeCardDynamicTintEnabled {
        return VideoCardAdaptiveContentColors(titleColor: defaultOnSurface, subtitleColor: defaultOnSurfaceVariant, isDarkSurface: isDarkTheme)
    }
    let isDarkSurface: Bool
    if isDarkTheme {
        isDarkSurface = true
    } else {
        var hasDarkWallpaper = false
        if !wallpaperSurfaceToned && wallpaperTintEnabled, let palette = wallpaperPalette {
            var localLuminance = interpolateWallpaperColor(palette: palette, yFraction: wallpaperYFraction).luminance
            if wallpaperGlassAlpha > 0 {
                let baseLuminance = isDarkTheme ? 0.05 : 0.92
                localLuminance = localLuminance * Double(wallpaperGlassAlpha) + baseLuminance * Double(1 - wallpaperGlassAlpha)
            }
            hasDarkWallpaper = localLuminance < 0.45
        }
        let hasValidCover = shouldUseCoverTintForCard(wallpaperTintEnabled: wallpaperTintEnabled, coverTint: coverTint)
        let hasDarkCover = hasValidCover && (coverTint?.luminance ?? 1) < 0.38
        isDarkSurface = hasDarkWallpaper || hasDarkCover
    }
    if isDarkSurface && !isDarkTheme {
        return VideoCardAdaptiveContentColors(titleColor: AppRGBA.white, subtitleColor: AppRGBA.white.withAlpha(0.78), isDarkSurface: true)
    }
    return VideoCardAdaptiveContentColors(titleColor: defaultOnSurface, subtitleColor: defaultOnSurfaceVariant, isDarkSurface: isDarkSurface)
}