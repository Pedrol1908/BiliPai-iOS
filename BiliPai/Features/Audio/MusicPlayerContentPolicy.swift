import Foundation

/// 上游 audio/screen/MusicPlayerContent.kt 的 Swift 对照：音乐播放页材质（3 种玻璃材质、正文色按 0.45 亮度阈值与对比度取优、暗亮主题正文 token 互换、沉浸面板 0.45 混合、玻璃容器 0.24/0.40 与 alpha 0.28/0.42、边框 0.42/0.28 与 alpha 0.30/0.22、强调色 4.5 对比与 #4D4D4D 底、封面色罩 0.18/0.34/0.50）。
let MUSIC_LIGHT_BACKGROUND_LUMINANCE_THRESHOLD: Float = 0.45
let MUSIC_IMMERSIVE_DARK_OVERLAY_FRACTION: Float = 0.45
let MUSIC_ACCENT_CONTRAST_FLOOR_HEX: UInt32 = 0xFF4D4D4D
let MUSIC_ACCENT_MIN_CONTRAST_RATIO: Float = 4.5
let MUSIC_ARTWORK_SCRIM_ALPHAS: [Float] = [0.18, 0.34, 0.50]

enum MusicGlassMaterialModeSpec: String, Equatable {
    case liquid
    case frosted
    case surface
}

struct MusicPlayerMaterialSpec: Equatable {
    var mode: MusicGlassMaterialModeSpec = .surface
    var backdropColorUnspecified: Bool = true
    var surfaceColorUnspecified: Bool = true
    var contentColorUnspecified: Bool = true
    var accentColorUnspecified: Bool = true
    var borderColorUnspecified: Bool = true
    var shadowColorUnspecified: Bool = true
    var likeColorUnspecified: Bool = true
}

struct MusicThemeContentTokensSpec: Equatable {
    let onLightBackgroundToken: String
    let onDarkBackgroundToken: String
}

struct MusicGlassTintSpec: Equatable {
    let lerpFraction: Float
    let alpha: Float
}

func resolveMusicPlayerThemeContentTokensSpec(surfaceLuminance: Float) -> MusicThemeContentTokensSpec {
    let isDark = surfaceLuminance < 0.5
    return MusicThemeContentTokensSpec(onLightBackgroundToken: isDark ? "inverseOnSurface" : "onSurface", onDarkBackgroundToken: isDark ? "onSurface" : "inverseOnSurface")
}

func resolveMusicPlayerContentColorChoiceSpec(backgroundColorLuminance: Float, targetContrast: Float, alternateContrast: Float, lightLuminanceThreshold: Float = MUSIC_LIGHT_BACKGROUND_LUMINANCE_THRESHOLD) -> String {
    let isLight = backgroundColorLuminance >= lightLuminanceThreshold
    let target = isLight ? "onLightBackground" : "onDarkBackground"
    let alternate = isLight ? "onDarkBackground" : "onLightBackground"
    return targetContrast >= alternateContrast ? target : alternate
}

func resolveMusicImmersivePanelFractionSpec(darkOverlayFraction: Float = MUSIC_IMMERSIVE_DARK_OVERLAY_FRACTION) -> Float {
    min(max(darkOverlayFraction, 0), 1)
}

func resolveMusicGlassContainerTintSpec(isDark: Bool) -> MusicGlassTintSpec {
    MusicGlassTintSpec(lerpFraction: isDark ? 0.24 : 0.40, alpha: isDark ? 0.28 : 0.42)
}

func resolveMusicGlassBorderTintSpec(isDark: Bool) -> MusicGlassTintSpec {
    MusicGlassTintSpec(lerpFraction: isDark ? 0.42 : 0.28, alpha: isDark ? 0.30 : 0.22)
}

func resolveMusicPlayerAccentChoiceSpec(primaryContrast: Float, inversePrimaryContrast: Float, whiteContrast: Float) -> String {
    if primaryContrast >= MUSIC_ACCENT_MIN_CONTRAST_RATIO { return "primary" }
    if inversePrimaryContrast >= MUSIC_ACCENT_MIN_CONTRAST_RATIO { return "inversePrimary" }
    if whiteContrast >= MUSIC_ACCENT_MIN_CONTRAST_RATIO { return "white" }
    return "white"
}