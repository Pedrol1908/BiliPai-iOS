import Foundation

/// 上游 home/components/LiquidGlassAdaptiveReadability.kt 的 Swift 对照：液态玻璃自适应可读性（采样亮度判定前景明暗、采样节流、窗口范围像素拷贝与过渡动画）。
struct LiquidGlassAdaptiveReadabilitySpec: Equatable {
    var luminance: Float
    var usesLightForeground: Bool
    var samplesOnWindowBounds: Bool = true
    var sampleIntervalMs: Int64 = 500
    var transitionsColor: Bool
    var currentIsDark: Bool
}

func resolveLiquidGlassAdaptiveReadabilitySpec(luminance: Float, componentMotionEnabled: Bool, reduceMotion: Bool) -> LiquidGlassAdaptiveReadabilitySpec {
    let l = luminance.isFinite ? min(max(luminance, 0), 1) : 0
    let lightForeground = l < 0.5
    return LiquidGlassAdaptiveReadabilitySpec(luminance: l, usesLightForeground: lightForeground, transitionsColor: componentMotionEnabled && !reduceMotion, currentIsDark: l < 0.35)
}

func shouldSampleLiquidGlassReadability(elapsedMs: Int64, intervalMs: Int64 = 500) -> Bool { elapsedMs >= max(intervalMs, 0) }