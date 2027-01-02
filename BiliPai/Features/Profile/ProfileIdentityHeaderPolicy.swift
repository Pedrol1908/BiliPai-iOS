import Foundation

/// 上游 profile/ProfileIdentityHeader.kt 的 Swift 对照：个人资料头部（昵称/UID 展示与复制反馈、滚动缩放与文字阴影、嵌套滚动与无障碍合并）。
struct ProfileIdentityHeaderSpec: Equatable {
    var name: String
    var uid: String
    var canCopyUid: Bool
    var scrollCollapseFraction: Float
    var usesShadowText: Bool = true
    var triggersHapticOnCopy: Bool = true
    var mergesSemantics: Bool = true
}

func resolveProfileIdentityHeaderSpec(name: String, uid: String, scrollOffsetPx: Float, collapseRangePx: Float, componentMotionEnabled: Bool, reduceMotion: Bool) -> ProfileIdentityHeaderSpec {
    let motion = componentMotionEnabled && !reduceMotion
    let range = max(collapseRangePx, 1)
    let fraction = motion ? min(max(scrollOffsetPx / range, 0), 1) : 0
    return ProfileIdentityHeaderSpec(name: name, uid: uid, canCopyUid: !uid.isEmpty, scrollCollapseFraction: fraction, triggersHapticOnCopy: motion)
}

func resolveProfileIdentityCopyText(uid: String) -> String? {
    let trimmed = uid.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? nil : "UID: \(trimmed)"
}