import Foundation

/// 上游 nearby/NearbyGlassSurface.kt 的 Swift 对照：附近设备接力浮层玻璃材质（严格以弹窗玻璃开关为准而非全局液态玻璃；低模糊预算与降低动效降级）。
struct NearbyGlassSurfaceSpec: Equatable {
    var usesGlassMaterial: Bool
    var globalLiquidGlassEnabled: Bool
    var popupGlassEnabled: Bool
    var lowBlurBudgetForced: Bool
    var reduceMotion: Bool
    var cornerRadiusDp: Float = 24
}

func resolveNearbyGlassSurfaceSpec(popupGlassEnabled: Bool, globalLiquidGlassEnabled: Bool, lowBlurBudgetForced: Bool, reduceMotion: Bool) -> NearbyGlassSurfaceSpec {
    let glass = popupGlassEnabled && !lowBlurBudgetForced
    return NearbyGlassSurfaceSpec(usesGlassMaterial: glass, globalLiquidGlassEnabled: globalLiquidGlassEnabled, popupGlassEnabled: popupGlassEnabled, lowBlurBudgetForced: lowBlurBudgetForced, reduceMotion: reduceMotion)
}

func shouldFollowGlobalLiquidGlassForNearbyOverlay() -> Bool { false }