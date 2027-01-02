import Foundation

/// 上游 profile/ProfileAvatarExpansion.kt 的 Swift 对照：头像下拉展开（嵌套滚动下拉进度、松手弹簧复位、触顶阈值与动效降级）。
struct ProfileAvatarExpansionSpec: Equatable {
    var progress: Float
    var maxPullPx: Float = 220
    var isPulling: Bool
    var triggersHaptic: Bool
    var animatesRelease: Bool
}

func resolveProfileAvatarExpansionSpec(pullPx: Float, startPullPx: Float = 24, componentMotionEnabled: Bool, reduceMotion: Bool) -> ProfileAvatarExpansionSpec {
    let motion = componentMotionEnabled && !reduceMotion
    let pull = max(pullPx, 0)
    let start = max(startPullPx, 0)
    let range = max(220 - start, 1)
    let progress = motion ? min(max((pull - start) / range, 0), 1) : 0
    return ProfileAvatarExpansionSpec(progress: progress, isPulling: pull > start, triggersHaptic: motion && progress >= 1, animatesRelease: motion)
}

func shouldConsumeProfileAvatarPullDown(atTop: Bool, draggingDown: Bool) -> Bool { atTop && draggingDown }