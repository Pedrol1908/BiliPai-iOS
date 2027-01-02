import Foundation

/// 上游 profile/ProfileAvatarEffect.kt 的 Swift 对照：个人页头像融合动效（随滚动收缩、窗口坐标锚定、透明度/描边、动效与无障碍降级）。
struct ProfileAvatarEffectSpec: Equatable {
    var scale: Float
    var alpha: Float
    var anchorX: Float
    var anchorY: Float
    var showsBorder: Bool
    var enabledByMotion: Bool
}

func resolveProfileAvatarEffectSpec(scrollOffsetPx: Float, collapseRangePx: Float, anchorX: Float, anchorY: Float, componentMotionEnabled: Bool, reduceMotion: Bool) -> ProfileAvatarEffectSpec {
    let range = max(collapseRangePx, 1)
    let progress = min(max(scrollOffsetPx / range, 0), 1)
    let motion = componentMotionEnabled && !reduceMotion
    return ProfileAvatarEffectSpec(scale: motion ? 1 - 0.4 * progress : 1, alpha: 1, anchorX: anchorX, anchorY: anchorY, showsBorder: progress > 0.5, enabledByMotion: motion)
}

func shouldClipProfileAvatarAsCircle() -> Bool { true }