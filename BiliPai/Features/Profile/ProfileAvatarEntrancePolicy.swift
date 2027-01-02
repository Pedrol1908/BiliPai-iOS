import Foundation

/// 上游 profile/ProfileAvatarEntrance.kt 的 Swift 对照：头像入场缩放（一次性播放；组件动效开且系统未降低动效、页面活跃、生命周期恢复且窗口聚焦才播）。
struct ProfileAvatarEntranceState: Equatable {
    var sourceSizeDp: Float
    var played: Bool = false
}

func shouldPlayProfileAvatarEntrance(componentMotionEnabled: Bool, systemReduceMotion: Bool, pageActive: Bool, lifecycleResumed: Bool, windowFocused: Bool, alreadyPlayed: Bool) -> Bool {
    componentMotionEnabled && !systemReduceMotion && pageActive && lifecycleResumed && windowFocused && !alreadyPlayed
}

func resolveProfileAvatarEntranceScale(entrance: ProfileAvatarEntranceState?, photoRange: Float) -> Float {
    guard let entrance = entrance, entrance.played, entrance.sourceSizeDp > 0 else { return 1 }
    let clamped = min(max(photoRange, 0), 1)
    return 1 - 0.25 * clamped
}

func shouldMarkProfileAvatarEntrancePlayedOnce() -> Bool { true }