import Foundation

/// 上游 settings/LiquidGlassLivePreview.kt 的 Swift 对照：液态玻璃预览（READABLE/BALANCED/PRISM 三锚点 0/0.5/1 与 0.001 吸附、6 参数线性插值、CUSTOM 按两段最小平方距离投影回滑块位置）。
let LIQUID_GLASS_PRESET_BALANCED_POSITION: Float = 0.5
let LIQUID_GLASS_PRESET_ANCHOR_EPSILON: Float = 0.001

struct LiquidGlassParamVectorSpec: Equatable {
    var progressiveBlurRadius: Float
    var progressiveBlurExtent: Float
    var progressiveBlurCurve: Float
    var contentReadability: Float
    var chromaticAberration: Float
    var contentDistortion: Float
}

struct LiquidGlassSliderResolutionSpec: Equatable {
    var preset: String
    var settings: LiquidGlassParamVectorSpec
}

func lerpLiquidGlassValueSpec(_ start: Float, _ end: Float, _ fraction: Float) -> Float {
    start + (end - start) * min(max(fraction, 0), 1)
}

func resolveLiquidGlassPresetSliderSettingsSpec(value: Float, readable: LiquidGlassParamVectorSpec, balanced: LiquidGlassParamVectorSpec, prism: LiquidGlassParamVectorSpec) -> LiquidGlassSliderResolutionSpec {
    let position = min(max(value, 0), 1)
    let distanceToBalanced = abs(position - LIQUID_GLASS_PRESET_BALANCED_POSITION)
    let preset: String
    if position <= LIQUID_GLASS_PRESET_ANCHOR_EPSILON { preset = "READABLE" }
    else if distanceToBalanced <= LIQUID_GLASS_PRESET_ANCHOR_EPSILON { preset = "BALANCED" }
    else if position >= 1 - LIQUID_GLASS_PRESET_ANCHOR_EPSILON { preset = "PRISM" }
    else { preset = "CUSTOM" }
    let start: LiquidGlassParamVectorSpec
    let end: LiquidGlassParamVectorSpec
    let fraction: Float
    if position <= LIQUID_GLASS_PRESET_BALANCED_POSITION {
        start = readable; end = balanced; fraction = position / LIQUID_GLASS_PRESET_BALANCED_POSITION
    } else {
        start = balanced; end = prism; fraction = (position - LIQUID_GLASS_PRESET_BALANCED_POSITION) / LIQUID_GLASS_PRESET_BALANCED_POSITION
    }
    func mix(_ a: Float, _ b: Float) -> Float { lerpLiquidGlassValueSpec(a, b, fraction) }
    return LiquidGlassSliderResolutionSpec(preset: preset, settings: LiquidGlassParamVectorSpec(progressiveBlurRadius: mix(start.progressiveBlurRadius, end.progressiveBlurRadius), progressiveBlurExtent: mix(start.progressiveBlurExtent, end.progressiveBlurExtent), progressiveBlurCurve: mix(start.progressiveBlurCurve, end.progressiveBlurCurve), contentReadability: mix(start.contentReadability, end.contentReadability), chromaticAberration: mix(start.chromaticAberration, end.chromaticAberration), contentDistortion: mix(start.contentDistortion, end.contentDistortion)))
}

func projectLiquidGlassSettingsOntoPresetSegmentSpec(settings: LiquidGlassParamVectorSpec, start: LiquidGlassParamVectorSpec, end: LiquidGlassParamVectorSpec) -> (fraction: Float, distanceSquared: Float) {
    let value = [settings.progressiveBlurRadius, settings.progressiveBlurExtent, settings.progressiveBlurCurve, settings.contentReadability, settings.chromaticAberration, settings.contentDistortion]
    let startVector = [start.progressiveBlurRadius, start.progressiveBlurExtent, start.progressiveBlurCurve, start.contentReadability, start.chromaticAberration, start.contentDistortion]
    let endVector = [end.progressiveBlurRadius, end.progressiveBlurExtent, end.progressiveBlurCurve, end.contentReadability, end.chromaticAberration, end.contentDistortion]
    var dot: Float = 0, lengthSquared: Float = 0
    for index in 0..<6 {
        let direction = endVector[index] - startVector[index]
        dot += (value[index] - startVector[index]) * direction
        lengthSquared += direction * direction
    }
    let fraction = lengthSquared > 0 ? min(max(dot / lengthSquared, 0), 1) : 0
    var distanceSquared: Float = 0
    for index in 0..<6 {
        let projected = startVector[index] + (endVector[index] - startVector[index]) * fraction
        let delta = value[index] - projected
        distanceSquared += delta * delta
    }
    return (fraction, distanceSquared)
}