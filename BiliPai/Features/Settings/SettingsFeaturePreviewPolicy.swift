import Foundation

/// 上游 settings/SettingsFeaturePreview.kt 的 Swift 对照：设置功能预览动画（时长、低模糊预算取 0dp、降动效静态帧、循环重启与滚动位置）。
struct SettingsFeaturePreviewSpec: Equatable {
    var animated: Bool
    var durationMs: Int64
    var blurRadiusDp: Float
    var loops: Bool
    var showsStaticFrame: Bool
    var scrollOffsetDp: Float
}

func resolveSettingsFeaturePreviewSpec(componentMotionEnabled: Bool, reduceMotion: Bool, lowBlurBudgetForced: Bool, scrollOffsetDp: Float) -> SettingsFeaturePreviewSpec {
    let animated = componentMotionEnabled && !reduceMotion
    return SettingsFeaturePreviewSpec(animated: animated, durationMs: animated ? 1600 : 0, blurRadiusDp: lowBlurBudgetForced ? 0 : 12, loops: animated, showsStaticFrame: !animated, scrollOffsetDp: max(scrollOffsetDp, 0))
}

func settingsFeaturePreviewProgress(elapsedMs: Int64, durationMs: Int64) -> Float {
    guard durationMs > 0 else { return 1 }
    let t = Float(elapsedMs % durationMs) / Float(durationMs)
    return min(max(t, 0), 1)
}