import Foundation

/// 上游 video/ui/section/OwnerDecoratedAvatar.kt 的 Swift 对照：UP 头像（头像框挂件 + 大会员/认证角标，角标数据取自已在播详情的用户卡片；圆形裁切、淡入）。
struct OwnerDecoratedAvatarSpec: Equatable {
    var faceUrl: String
    var ownerMid: Int64
    var isBigMember: Bool
    var isVerified: Bool
    var hasAvatarFrame: Bool
    var circularClip: Bool = true
    var crossfade: Bool = true
}

func resolveOwnerDecoratedAvatarSpec(faceUrl: String, ownerMid: Int64, stats: (isBigMember: Bool, isVerified: Bool, avatarFrameUrl: String?)?) -> OwnerDecoratedAvatarSpec {
    let frame = stats?.avatarFrameUrl?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return OwnerDecoratedAvatarSpec(faceUrl: faceUrl, ownerMid: ownerMid, isBigMember: stats?.isBigMember ?? false, isVerified: stats?.isVerified ?? false, hasAvatarFrame: !frame.isEmpty)
}

func shouldFetchOwnerCardStats(ownerMid: Int64) -> Bool { ownerMid > 0 }