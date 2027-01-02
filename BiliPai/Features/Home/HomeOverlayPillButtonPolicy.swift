import Foundation

/// 上游 home/components/HomeOverlayPillButton.kt 的 Swift 对照：首页浮层胶囊按钮玻璃门控（系统版本 + 低模糊预算降级；backdrop 只接独立内容录制层防自采样）。
struct HomeOverlayPillButtonSpec: Equatable {
    var usesLiquidGlass: Bool
    var backdropAccepted: Bool
    var requiresIndependentContentRecordingLayer: Bool = true
    var allowsSelfSampling: Bool = false
}

func resolveHomeOverlayPillButtonSpec(liquidGlassEnabled: Bool, sdkInt: Int, lowBlurBudgetForced: Bool, hasIndependentBackdrop: Bool) -> HomeOverlayPillButtonSpec {
    let glass = liquidGlassEnabled && sdkInt >= 31 && !lowBlurBudgetForced
    return HomeOverlayPillButtonSpec(usesLiquidGlass: glass, backdropAccepted: glass && hasIndependentBackdrop)
}

func shouldRejectSelfSamplingHomeOverlayBackdrop() -> Bool { true }