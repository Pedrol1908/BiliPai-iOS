import Foundation

/// 上游 home/components/LiquidGlassTuning.kt 的 Swift 对照：液态玻璃调校参数（进度/强度归一、预设与可读性模式、旧版迁移、渐进模糊起止与曲线）。
let BILIPAI_PROGRESSIVE_TOP_BLUR_START_FRACTION: Float = 0.0

func normalizeLiquidGlassProgress(_ value: Float) -> Float { min(max(value.isFinite ? value : 0, 0), 1) }
func normalizeLiquidGlassStrength(_ value: Float) -> Float { min(max(value.isFinite ? value : 0, 0), 1) }
func resolveLiquidGlassStrengthFromProgress(_ progress: Float) -> Float { normalizeLiquidGlassProgress(progress) }
func resolveLegacyLiquidGlassProgress(_ legacyProgress: Float) -> Float { normalizeLiquidGlassProgress(legacyProgress) }

struct LiquidGlassTuningSpec: Equatable {
    var readabilityMode: String
    var mode: String
    var progress: Float
    var strength: Float
    var backdropBlurRadius: Float
    var progressiveBlurRadius: Float
    var progressiveBlurStartFraction: Float
    var progressiveBlurEndFraction: Float
    var progressiveBlurCurve: Float
    var surfaceAlpha: Float
    var whiteOverlayAlpha: Float
    var saturation: Float
    var refractionAmount: Float
    var refractionHeight: Float
}

func resolveLiquidGlassTuningSpec(readabilityMode: String, mode: String, progress: Float, strength: Float, preset: String) -> LiquidGlassTuningSpec {
    let p = normalizeLiquidGlassProgress(progress)
    let s = normalizeLiquidGlassStrength(strength)
    return LiquidGlassTuningSpec(readabilityMode: readabilityMode, mode: mode, progress: p, strength: s, backdropBlurRadius: 24 * s, progressiveBlurRadius: 18 * s, progressiveBlurStartFraction: BILIPAI_PROGRESSIVE_TOP_BLUR_START_FRACTION, progressiveBlurEndFraction: 0.35 + 0.25 * p, progressiveBlurCurve: 1.6, surfaceAlpha: 0.12 + 0.2 * p, whiteOverlayAlpha: 0.06 * p, saturation: 1 + 0.3 * s, refractionAmount: 18 * s, refractionHeight: 12 * s)
}