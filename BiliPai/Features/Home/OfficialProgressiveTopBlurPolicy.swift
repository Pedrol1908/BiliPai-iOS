import Foundation

/// 上游 home/components/OfficialProgressiveTopBlur.kt 的 Swift 对照：官方渐进顶部模糊（Android 31+ RuntimeShader 门槛、模糊半径、起止比例与曲线、低性能降级与帧采样）。
struct OfficialProgressiveTopBlurSpec: Equatable {
    var supported: Bool
    var blurRadiusDp: Float
    var startFraction: Float
    var endFraction: Float
    var curvePower: Float
    var usesRuntimeShader: Bool
    var usesFallbackScrim: Bool
    var clipsToBounds: Bool = true
}

func resolveOfficialProgressiveTopBlurSpec(sdkInt: Int, blurEnabled: Bool, blurRadiusDp: Float, startFraction: Float, endFraction: Float, lowPerformanceMode: Bool) -> OfficialProgressiveTopBlurSpec {
    let supported = sdkInt >= 31
    let active = blurEnabled && supported && !lowPerformanceMode
    let start = min(max(startFraction, 0), 1)
    let end = max(min(max(endFraction, 0), 1), start + 0.05)
    return OfficialProgressiveTopBlurSpec(supported: supported, blurRadiusDp: active ? min(max(blurRadiusDp, 0), 48) : 0, startFraction: start, endFraction: end, curvePower: 1.5, usesRuntimeShader: active, usesFallbackScrim: blurEnabled && !active)
}

func resolveOfficialProgressiveBlurAlpha(fraction: Float, startFraction: Float, endFraction: Float, curvePower: Float) -> Float {
    let span = max(endFraction - startFraction, 0.0001)
    let t = min(max((fraction - startFraction) / span, 0), 1)
    return pow(1 - t, max(curvePower, 0.1))
}