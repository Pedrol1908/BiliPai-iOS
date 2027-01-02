import Foundation

/// 上游 home/HomePullRefreshMotion.kt 的 Swift 对照：首页下拉刷新位移（距离只在协程采样，位移 State 只供图层读取避免逐帧重组 Pager 页面；按刷新指示器样式与弹簧收敛）。
struct HomePullRefreshMotionSpec: Equatable {
    var distancePx: Float
    var fraction: Float
    var contentOffsetPx: Float
    var usesGraphicsLayerOnly: Bool = true
    var recomposesPagerPages: Bool = false
}

func resolveHomePullRefreshMotionSpec(distancePx: Float, refreshThresholdPx: Float) -> HomePullRefreshMotionSpec {
    let distance = max(distancePx, 0)
    let threshold = max(refreshThresholdPx, 1)
    let fraction = min(distance / threshold, 1)
    return HomePullRefreshMotionSpec(distancePx: distance, fraction: fraction, contentOffsetPx: distance * 0.5)
}

func shouldSampleHomePullDistanceInCoroutine() -> Bool { true }