import Foundation

/// 上游 home/components/liquid/Lens.kt 的 Swift 对照：首页液态玻璃 lens 透传参数（与设计系统控件共用同一 Kyant lens）。
struct LensParameters: Equatable {
    var refractionHeight: Float
    var refractionAmount: Float
    var depthEffect: Bool = false
    var chromaticAberration: Float = 0
    var chromaticEdgeBand: Float? = nil
    var chromaticBandHorizontal: Bool = false
    var qualityTier: String? = nil
    var preferFastDispersion: Bool = false
}

func resolveLensParameters(refractionHeight: Float, refractionAmount: Float, depthEffect: Bool = false, chromaticAberration: Float = 0, chromaticEdgeBand: Float? = nil, chromaticBandHorizontal: Bool = false, qualityTier: String? = nil, preferFastDispersion: Bool = false) -> LensParameters {
    LensParameters(refractionHeight: refractionHeight, refractionAmount: refractionAmount, depthEffect: depthEffect, chromaticAberration: chromaticAberration, chromaticEdgeBand: chromaticEdgeBand, chromaticBandHorizontal: chromaticBandHorizontal, qualityTier: qualityTier, preferFastDispersion: preferFastDispersion)
}

func shouldUseSharedLensImplementation() -> Bool { true }