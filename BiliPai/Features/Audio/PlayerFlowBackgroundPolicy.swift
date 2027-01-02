import Foundation

/// 上游 audio/lyrics/halcyon/PlayerFlowBackground.kt 的 Swift 对照：沉浸歌词下流动背景层（仅在动画门控与播放器活跃时漂移、14s 线性循环）。
struct PlayerFlowBackgroundSpec: Equatable {
    var animateRequested: Bool
    var animationGateActive: Bool
    var playerSurfaceActive: Bool
    var driftDurationMillis: Int64 = 14000
    var easingLinear: Bool = true
    var repeatsIndefinitely: Bool = true

    var isAnimating: Bool { animateRequested && animationGateActive && playerSurfaceActive }
}

func resolvePlayerFlowBackgroundSpec(animate: Bool, animationGateActive: Bool, playerSurfaceActive: Bool) -> PlayerFlowBackgroundSpec {
    PlayerFlowBackgroundSpec(animateRequested: animate, animationGateActive: animationGateActive, playerSurfaceActive: playerSurfaceActive)
}

func shouldRenderPlayerFlowBackground(animate: Bool, playerSurfaceActive: Bool) -> Bool { animate && playerSurfaceActive }