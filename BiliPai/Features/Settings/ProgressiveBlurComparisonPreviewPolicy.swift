import Foundation

/// 上游 settings/ProgressiveBlurComparisonPreview.kt 的 Swift 对照：渐进模糊对比预览（采样进度滑杆、左右对比布局、SDK 31 门槛与降级遮罩）。
struct ProgressiveBlurComparisonPreviewSpec: Equatable {
    var sampleProgress: Float
    var showsBlurPreview: Bool
    var showsScrimFallback: Bool
    var usesSideBySideComparison: Bool = true
    var blurRadiusDp: Float
    var fallbackNotice: String?
}

func resolveProgressiveBlurComparisonPreviewSpec(sampleProgress: Float, sdkInt: Int, blurEnabled: Bool) -> ProgressiveBlurComparisonPreviewSpec {
    let p = min(max(sampleProgress, 0), 1)
    let supported = sdkInt >= 31
    let active = blurEnabled && supported
    return ProgressiveBlurComparisonPreviewSpec(sampleProgress: p, showsBlurPreview: active, showsScrimFallback: blurEnabled && !active, blurRadiusDp: active ? 24 * p : 0, fallbackNotice: (!supported && blurEnabled) ? "当前系统版本不支持实时模糊，已回退遮罩" : nil)
}

func shouldAnimateProgressiveBlurComparison() -> Bool { true }