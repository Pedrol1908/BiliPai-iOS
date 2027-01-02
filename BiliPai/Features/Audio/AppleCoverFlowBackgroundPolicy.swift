import Foundation

/// 上游 audio/lyrics/halcyon/AppleCoverFlowBackground.kt 的 Swift 对照：歌词封面流背景（封面位图饱和度滤镜、倒影渐变、尺寸缩放、裁剪与插画资源不可用时的回退）。
struct AppleCoverFlowBackgroundSpec: Equatable {
    var hasCover: Bool
    var saturation: Float = 1.2
    var reflectionEnabled: Bool = true
    var coverScale: Float
    var clipsToBounds: Bool = true
    var usesGradientFallback: Bool
}

func resolveAppleCoverFlowBackgroundSpec(hasCover: Bool, coverScale: Float, componentMotionEnabled: Bool, reduceMotion: Bool) -> AppleCoverFlowBackgroundSpec {
    let motion = componentMotionEnabled && !reduceMotion
    return AppleCoverFlowBackgroundSpec(hasCover: hasCover, coverScale: motion ? min(max(coverScale, 1), 1.2) : 1, usesGradientFallback: !hasCover)
}

func resolveAppleCoverFlowColorMatrixSaturation(_ saturation: Float) -> Float { min(max(saturation, 0), 2) }
func shouldRenderAppleCoverFlowReflection(hasCover: Bool) -> Bool { hasCover }