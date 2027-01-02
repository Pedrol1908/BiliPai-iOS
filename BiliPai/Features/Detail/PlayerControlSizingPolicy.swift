import Foundation

/// 上游 video/ui/overlay/PlayerControlSizing.kt 的 Swift 对照：播放器控件垂直点击扩展限制在 chrome 槽位内，水平触控策略保持不变。
struct PlayerControlTouchBounds: Equatable {
    var minimumWidthDp: Float
    var minimumHeightDp: Float
    var horizontalPolicyUnchanged: Bool = true
}

func resolvePlayerControlTouchBounds(heightDp: Float, platformMinimumWidthDp: Float = 44, platformMinimumHeightDp: Float = 44) -> PlayerControlTouchBounds {
    PlayerControlTouchBounds(minimumWidthDp: max(platformMinimumWidthDp, 0), minimumHeightDp: max(heightDp, 0), horizontalPolicyUnchanged: true)
}

func clampPlayerControlTouchHeightToSlot(slotHeightDp: Float, requestedHeightDp: Float) -> Float {
    min(max(requestedHeightDp, 0), max(slotHeightDp, 0))
}

func shouldExpandPlayerControlHitAreaVertically(slotHeightDp: Float) -> Bool { slotHeightDp > 0 }