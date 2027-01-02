import Foundation

/// 上游 profile/ProfileExpandedAvatar.kt 的 Swift 对照：头像大图展开（下拉进度映射、圆角形变、渐进模糊与文字遮罩、嵌套滚动与动效降级）。
struct ProfileExpandedAvatarSpec: Equatable {
    var expandedFraction: Float
    var cornerRadiusDp: Float
    var blurRadiusDp: Float
    var showsTextMask: Bool
    var animates: Bool
}

func resolveProfileExpandedAvatarSpec(scrollOffsetPx: Float, expandRangePx: Float, componentMotionEnabled: Bool, reduceMotion: Bool) -> ProfileExpandedAvatarSpec {
    let range = max(expandRangePx, 1)
    let progress = min(max(-scrollOffsetPx / range, 0), 1)
    let motion = componentMotionEnabled && !reduceMotion
    return ProfileExpandedAvatarSpec(expandedFraction: motion ? progress : 0, cornerRadiusDp: 64 * (1 - progress), blurRadiusDp: motion ? 24 * progress : 0, showsTextMask: progress > 0.1, animates: motion)
}

func shouldInterceptProfileAvatarNestedScroll(pullingDown: Bool, atTop: Bool) -> Bool { pullingDown && atTop }