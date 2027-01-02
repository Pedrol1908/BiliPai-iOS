import Foundation

/// 上游 video/screen/PlayerCollapseFlingConnection.kt 的 Swift 对照：播放器折叠抛掷连接（未启用或范围无效时返回原滚动连接；抛掷阈值 400dp；降低动效时不做空间动画）。
struct PlayerCollapseFlingSpec: Equatable {
    var enabled: Bool
    var rangePx: Float
    var flingThresholdPx: Float
    var snapOnRelease: Bool
    var animatesFling: Bool
}

func resolvePlayerCollapseFlingSpec(enabled: Bool, rangePx: Float, density: Float, snapOnRelease: Bool = true, componentMotionEnabled: Bool, reduceMotion: Bool) -> PlayerCollapseFlingSpec {
    let animates = !reduceMotion && componentMotionEnabled
    return PlayerCollapseFlingSpec(enabled: enabled && rangePx > 0, rangePx: max(rangePx, 0), flingThresholdPx: 400 * max(density, 0), snapOnRelease: snapOnRelease, animatesFling: animates && enabled && rangePx > 0)
}

func shouldSettlePlayerCollapseOnRelease(velocityPx: Float, thresholdPx: Float, currentProgress: Float) -> Bool {
    abs(velocityPx) >= max(thresholdPx, 1) || currentProgress > 0.5
}

func shouldBypassPlayerCollapseFlingConnection(enabled: Bool, rangePx: Float) -> Bool { !enabled || rangePx <= 0 }