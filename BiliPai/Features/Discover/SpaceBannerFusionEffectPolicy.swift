import Foundation

/// 上游 space/SpaceBannerFusionEffect.kt 的 Swift 对照：空间头图融合效果（头图与列表共用滚动进度、圆角裁切、窗口坐标对齐与降动效降级）。
struct SpaceBannerFusionEffectSpec: Equatable {
    var progress: Float
    var cornerRadiusDp: Float
    var clipsToRoundedRect: Bool = true
    var alignsToWindowCoordinates: Bool = true
    var animatesFusion: Bool
}

func resolveSpaceBannerFusionEffectSpec(scrollOffsetPx: Float, collapseRangePx: Float, cornerRadiusDp: Float, componentMotionEnabled: Bool, reduceMotion: Bool) -> SpaceBannerFusionEffectSpec {
    let range = max(collapseRangePx, 1)
    let progress = min(max(scrollOffsetPx / range, 0), 1)
    let motion = componentMotionEnabled && !reduceMotion
    return SpaceBannerFusionEffectSpec(progress: motion ? progress : (scrollOffsetPx > 0 ? 1 : 0), cornerRadiusDp: max(cornerRadiusDp, 0), animatesFusion: motion)
}

func shouldUseStaticBannerHeader(reduceMotion: Bool) -> Bool { reduceMotion }