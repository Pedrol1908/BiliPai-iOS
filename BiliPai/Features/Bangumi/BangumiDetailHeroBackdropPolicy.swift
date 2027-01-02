import Foundation

/// 上游 bangumi/BangumiDetailHeroBackdrop.kt 的 Swift 对照：番剧详情头图折叠比例（首项之后恒为 1）与动效开关组合。
func bangumiHeroCollapseFraction(firstVisibleIndex: Int, offsetPx: Int, heightPx: Float) -> Float {
    if firstVisibleIndex > 0 { return 1 }
    return min(max(Float(offsetPx) / max(heightPx, 1), 0), 1)
}

struct BangumiHeroBackdropMotionSpec: Equatable {
    var liquidGlassEnabled: Bool
    var reducedMotion: Bool
    var lowBlurBudgetForced: Bool
    var usesSharedUpSpaceBannerEffect: Bool
    var nativeNonGlassHeaderKeepsOriginalScrollBehavior: Bool = true
}

func resolveBangumiHeroBackdropMotionSpec(liquidGlassEnabled: Bool, reducedMotion: Bool, lowBlurBudgetForced: Bool) -> BangumiHeroBackdropMotionSpec {
    BangumiHeroBackdropMotionSpec(liquidGlassEnabled: liquidGlassEnabled, reducedMotion: reducedMotion, lowBlurBudgetForced: lowBlurBudgetForced, usesSharedUpSpaceBannerEffect: liquidGlassEnabled && !reducedMotion && !lowBlurBudgetForced)
}