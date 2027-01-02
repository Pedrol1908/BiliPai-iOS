import Foundation

/// 上游 video/screen/StackedPlayerViewport.kt 的 Swift 对照：平板详情堆叠播放器视口（折叠状态、暂停/全屏或画中画、嵌套滚动连接、动效开且未降动效才折叠动画）。
struct StackedPlayerViewportSpec: Equatable {
    var bvid: String
    var cid: Int64
    var paused: Bool
    var fullscreenOrPip: Bool
    var collapseProgress: Float
    var pinnedToTop: Bool
    var animatesCollapse: Bool
    var clipsToBounds: Bool = true
}

func resolveStackedPlayerViewportSpec(bvid: String, cid: Int64, paused: Bool, fullscreenOrPip: Bool, collapseProgress: Float, componentMotionEnabled: Bool, reduceMotion: Bool) -> StackedPlayerViewportSpec {
    let progress = min(max(collapseProgress, 0), 1)
    return StackedPlayerViewportSpec(bvid: bvid, cid: cid, paused: paused, fullscreenOrPip: fullscreenOrPip, collapseProgress: progress, pinnedToTop: progress >= 1, animatesCollapse: componentMotionEnabled && !reduceMotion)
}

func shouldBlockTabletDetailScrollWhilePlayerCollapsing(collapseProgress: Float, fullscreenOrPip: Bool) -> Bool {
    fullscreenOrPip || (collapseProgress > 0 && collapseProgress < 1)
}