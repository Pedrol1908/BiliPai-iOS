import Foundation

/// 上游 video/screen/VideoCommentRefreshContainer.kt 的 Swift 对照：评论区下拉刷新容器（下拉位移累积与阈值、松手触发刷新、回弹动画、指示器透明度与裁切）。
struct VideoCommentRefreshContainerSpec: Equatable {
    var pullOffsetPx: Float
    var pullFraction: Float
    var triggersRefresh: Bool
    var indicatorAlpha: Float
    var clipsToBounds: Bool = true
    var animatesRelease: Bool
}

func resolveVideoCommentRefreshContainerSpec(pullOffsetPx: Float, thresholdPx: Float, isRefreshing: Bool, componentMotionEnabled: Bool) -> VideoCommentRefreshContainerSpec {
    let offset = max(pullOffsetPx, 0)
    let threshold = max(thresholdPx, 1)
    let fraction = min(offset / threshold, 1)
    return VideoCommentRefreshContainerSpec(pullOffsetPx: offset, pullFraction: fraction, triggersRefresh: !isRefreshing && offset >= threshold, indicatorAlpha: min(fraction * 1.4, 1), animatesRelease: componentMotionEnabled)
}

func shouldConsumeVideoCommentPullGesture(pullOffsetPx: Float, atTop: Bool, isRefreshing: Bool) -> Bool {
    atTop && !isRefreshing && pullOffsetPx > 0
}

func resolveVideoCommentRefreshIndicatorAlpha(fraction: Float) -> Float { min(max(fraction, 0) * 1.4, 1) }