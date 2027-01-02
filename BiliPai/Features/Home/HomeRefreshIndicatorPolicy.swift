import Foundation

/// 上游 home/components/HomeRefreshIndicator.kt 的 Swift 对照：首页刷新指示器（下拉进度驱动缩放/透明度、刷新中旋转动画、文案与动效降级）。
struct HomeRefreshIndicatorSpec: Equatable {
    var visible: Bool
    var pullFraction: Float
    var scale: Float
    var alpha: Float
    var rotatesWhileRefreshing: Bool
    var label: String
}

func resolveHomeRefreshIndicatorSpec(isRefreshing: Bool, pullFraction: Float, componentMotionEnabled: Bool, reduceMotion: Bool) -> HomeRefreshIndicatorSpec {
    let p = min(max(pullFraction, 0), 1)
    let visible = isRefreshing || p > 0.02
    let label = isRefreshing ? "正在刷新" : "下拉刷新"
    return HomeRefreshIndicatorSpec(visible: visible, pullFraction: p, scale: 0.8 + 0.2 * p, alpha: min(p * 2, 1), rotatesWhileRefreshing: isRefreshing && componentMotionEnabled && !reduceMotion, label: label)
}

func shouldTriggerHomeRefreshOnRelease(pullFraction: Float, threshold: Float = 1) -> Bool { pullFraction >= threshold }