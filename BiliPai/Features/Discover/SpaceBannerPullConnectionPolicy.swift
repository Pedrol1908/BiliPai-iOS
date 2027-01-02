import Foundation

/// 上游 space/SpaceBannerPullConnection.kt 的 Swift 对照：空间轮播头图下拉（橡胶系数 0.78、超过 50% 最大下拉松手直接展开全图预览、220ms 交接保持、回弹）。
let SPACE_BANNER_PULL_RUBBER_COEFFICIENT: Float = 0.78
let SPACE_BANNER_FULL_PREVIEW_PULL_FRACTION: Float = 0.50
let SPACE_BANNER_FULL_PREVIEW_HANDOFF_HOLD_MS: Int64 = 220

func shouldExpandSpaceBannerToFullPreview(offsetPx: Float, maxPullPx: Float, thresholdFraction: Float = SPACE_BANNER_FULL_PREVIEW_PULL_FRACTION) -> Bool {
    if maxPullPx <= 0 || thresholdFraction <= 0 { return false }
    return offsetPx >= maxPullPx * thresholdFraction
}

func resolveSpaceBannerPullResistance(dragPx: Float, maxPullPx: Float) -> Float {
    let maxPull = max(maxPullPx, 1)
    let clamped = min(max(dragPx, 0), maxPull)
    return clamped * SPACE_BANNER_PULL_RUBBER_COEFFICIENT
}

func resolveSpaceBannerHandoffHoldMs() -> Int64 { SPACE_BANNER_FULL_PREVIEW_HANDOFF_HOLD_MS }