import Foundation

/// 上游 profile/ProfileHeaderMotion.kt 的 Swift 对照：资料头部滚动展开比例与松手吸附目标（60% 剩余高度阈值、向上 1000px/s 捷径）。
func resolveProfileHeaderExpandedFraction(offsetPx: Float, collapseRangePx: Float) -> Float {
    if collapseRangePx <= 0 { return 1 }
    return min(max(1 - offsetPx / collapseRangePx, 0), 1)
}

func resolveProfileHeaderSnapOffset(offsetPx: Float, rangePx: Float, velocity: Float) -> Float? {
    if rangePx <= 0 || offsetPx <= 0 || offsetPx >= rangePx { return nil }
    let expanded = resolveProfileHeaderExpandedFraction(offsetPx: offsetPx, collapseRangePx: rangePx)
    return (expanded < 0.6 || velocity > 1000) ? rangePx : 0
}