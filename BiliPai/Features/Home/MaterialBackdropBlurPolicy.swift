import Foundation

/// 上游 home/components/MaterialBackdropBlur.kt 的 Swift 对照：经典磨砂固定分辨率采样（sigma=radius*0.45、padding≥3*sigma、downscale=1、noise=0）。
struct MaterialBackdropBlurParameters: Equatable {
    var sigma: Float
    var padding: Float
    var downscaleFactor: Float = 1
    var noiseCoefficient: Float = 0
    var usesCachedEffect: Bool = true
}

func resolveMaterialBackdropBlurParameters(radiusPx: Float, fixedResolutionBlur: Bool, existingPadding: Float = 0) -> MaterialBackdropBlurParameters? {
    if !fixedResolutionBlur { return nil }
    let sigma = max(radiusPx, 0) * 0.45
    let padding = max(existingPadding, sigma * 3)
    return MaterialBackdropBlurParameters(sigma: sigma, padding: padding)
}

func shouldUseClassicBlurFallback(radiusPx: Float, fixedResolutionBlur: Bool) -> Bool {
    !fixedResolutionBlur || radiusPx <= 0
}

/// 与现有模糊的半径到高斯 sigma 换算一致，不改变用户选择的模糊强度。
func resolveMaterialBackdropSigma(radiusPx: Float) -> Float { max(radiusPx, 0) * 0.45 }