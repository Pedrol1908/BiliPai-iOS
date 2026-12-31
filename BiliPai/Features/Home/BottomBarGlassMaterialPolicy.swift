import Foundation

/// 上游 BottomBarGlassMaterialPolicy.kt 的 Swift 对照：底栏玻璃材质规格/容器透明度/滚动时长与液态玻璃着色器 uniform。
enum BottomBarLiquidGlassPreset: Equatable {
    case bilipaiTuned, ios26Refined
}

struct LiquidGlassTuning: Equatable {
    var backdropBlurRadius: Float
    var refractionHeight: Float
    var refractionAmount: Float
    var contentDistortionScale: Float
    var shellChromaticAberrationAmount: Float
    var surfaceAlpha: Float
}

func resolveLiquidGlassTuning(progress: Float = 0.5) -> LiquidGlassTuning {
    let p = min(max(progress, 0), 1)
    return LiquidGlassTuning(backdropBlurRadius: 18 + 12 * p, refractionHeight: 10 + 6 * p, refractionAmount: 6 + 4 * p, contentDistortionScale: 1, shellChromaticAberrationAmount: 0.15 + 0.2 * p, surfaceAlpha: 0.32 + 0.16 * p)
}

struct GlassColor: Equatable {
    var alpha: Float
    static let transparent = GlassColor(alpha: 0)
    func withAlpha(_ value: Float) -> GlassColor { GlassColor(alpha: min(max(value, 0), 1)) }
}

struct BottomBarInnerRimGlowSpec: Equatable {
    let radiusDp: Float
    let alpha: Float
}

struct BottomBarShellShaderSpec: Equatable {
    let thicknessDp: Float
    let refractIndex: Float
    let refractIntensity: Float
}

struct BottomBarGlassMaterialSpec: Equatable {
    let blurRadiusDp: Float?
    let vibrancy: Bool
    let shellRefractionHeightDp: Float
    let shellRefractionAmountDp: Float
    let shellChromaticAberration: Float
    let foregroundTint: GlassColor
    let highlightWidthScale: Float
    let shadowAlphaScale: Float
    let innerRimGlow: BottomBarInnerRimGlowSpec?
    let shellShader: BottomBarShellShaderSpec?
}

struct LiquidGlassShaderUniforms: Equatable {
    let centerX: Float
    let centerY: Float
    let halfWidth: Float
    let halfHeight: Float
    let cornerRadiusPx: Float
    let thicknessPx: Float
    let refractIndex: Float
    let refractIntensity: Float
    let resolutionX: Float
    let resolutionY: Float
}

enum BottomBarGlassMaterialPolicy {
    private static func biliPaiTuned(_ tuning: LiquidGlassTuning) -> BottomBarGlassMaterialSpec {
        BottomBarGlassMaterialSpec(blurRadiusDp: tuning.backdropBlurRadius, vibrancy: true, shellRefractionHeightDp: tuning.refractionHeight * tuning.contentDistortionScale, shellRefractionAmountDp: tuning.refractionAmount * tuning.contentDistortionScale, shellChromaticAberration: tuning.shellChromaticAberrationAmount, foregroundTint: .transparent, highlightWidthScale: 1, shadowAlphaScale: 1, innerRimGlow: nil, shellShader: nil)
    }

    private static func ios26(motionProgress: Float, pressProgress: Float, scrollProgress: Float, tuning: LiquidGlassTuning) -> BottomBarGlassMaterialSpec {
        let scrollLift = min(max(scrollProgress, 0), 1)
        let alpha = 0.09 + (0.16 - 0.09) * scrollLift
        return BottomBarGlassMaterialSpec(blurRadiusDp: tuning.backdropBlurRadius, vibrancy: true, shellRefractionHeightDp: tuning.refractionHeight * tuning.contentDistortionScale, shellRefractionAmountDp: tuning.refractionAmount * tuning.contentDistortionScale, shellChromaticAberration: 0, foregroundTint: .transparent, highlightWidthScale: 1, shadowAlphaScale: 1, innerRimGlow: BottomBarInnerRimGlowSpec(radiusDp: 5, alpha: alpha), shellShader: nil)
    }

    static func resolveBottomBarGlassMaterialSpec(preset: BottomBarLiquidGlassPreset, isDarkTheme: Bool, isScrolling: Bool, scrollProgress: Float? = nil, glassEnabled: Bool, motionProgress: Float, pressProgress: Float, liquidGlassTuning: LiquidGlassTuning = resolveLiquidGlassTuning(progress: 0.5)) -> BottomBarGlassMaterialSpec {
        if !glassEnabled {
            return BottomBarGlassMaterialSpec(blurRadiusDp: nil, vibrancy: false, shellRefractionHeightDp: 0, shellRefractionAmountDp: 0, shellChromaticAberration: 0, foregroundTint: .transparent, highlightWidthScale: 1, shadowAlphaScale: 1, innerRimGlow: nil, shellShader: nil)
        }
        let progress = scrollProgress ?? (isScrolling ? 1 : 0)
        switch preset {
        case .bilipaiTuned: return biliPaiTuned(liquidGlassTuning)
        case .ios26Refined: return ios26(motionProgress: motionProgress, pressProgress: pressProgress, scrollProgress: progress, tuning: liquidGlassTuning)
        }
    }

    static func resolveBottomBarGlassMaterialContainerColor(surfaceColor: GlassColor, preset: BottomBarLiquidGlassPreset, glassEnabled: Bool, fallbackAlpha: Float, liquidGlassTuning: LiquidGlassTuning = resolveLiquidGlassTuning(progress: 0.5)) -> GlassColor {
        if !glassEnabled { return surfaceColor.withAlpha(fallbackAlpha) }
        return surfaceColor.withAlpha(liquidGlassTuning.surfaceAlpha)
    }

    static func resolveBottomBarMaterialScrollAnimationDurationMillis(isScrolling: Bool) -> Int {
        isScrolling ? 140 : 420
    }

    static func resolveLiquidGlassShaderUniforms(widthPx: Float, heightPx: Float, paddingPx: Float, cornerRadiusPx: Float, thicknessPx: Float, refractIndex: Float, refractIntensity: Float, intensityScale: Float) -> LiquidGlassShaderUniforms {
        let halfWidth = widthPx / 2
        let halfHeight = heightPx / 2
        let maxRadius = min(halfWidth, halfHeight)
        return LiquidGlassShaderUniforms(centerX: paddingPx + halfWidth, centerY: paddingPx + halfHeight, halfWidth: halfWidth, halfHeight: halfHeight, cornerRadiusPx: min(max(cornerRadiusPx, 0), maxRadius), thicknessPx: thicknessPx, refractIndex: refractIndex, refractIntensity: max(refractIntensity * intensityScale, 0), resolutionX: widthPx + paddingPx * 2, resolutionY: heightPx + paddingPx * 2)
    }
}