import Foundation

/// 上游 video/ui/pager/PortraitVideoEngagementSeed.kt 的 Swift 对照：详情→竖屏交接保留公开计数与已确认互动关系字段。
struct PortraitEngagementSeed: Equatable {
    var isLoggedIn: Bool = false
    var isVip: Bool = false
    var likeCount: Int = 0
    var totalCoinCount: Int = 0
    var favoriteCount: Int = 0
    var isRepost: Bool = false
    var isLiked: Bool = false
    var likeStatusKnown: Bool = false
    var isFollowing: Bool = false
    var followStatusKnown: Bool = false
    var relationshipStatusKnown: Bool = false
    var isFavorited: Bool = false
    var isDisliked: Bool = false
    var coinCount: Int = 0
}

struct PortraitEngagementRootState: Equatable {
    var bvid: String = ""
    var aid: Int64 = 0
    var ownerMid: Int64 = 0
    var accountSessionMatches: Bool = false
    var likeStatusKnown: Bool = false
    var isLiked: Bool = false
    var likeCount: Int = 0
    var followStatusKnown: Bool = false
    var isFollowing: Bool = false
    var relationshipStatusKnown: Bool = false
    var isFavorited: Bool = false
    var favoriteCount: Int = 0
    var isDisliked: Bool = false
    var coinCount: Int = 0
    var totalCoinCount: Int = 0
}

/// 根状态仅在 bvid/aid 匹配且账号会话一致时参与合并；确认字段覆盖公开计数，未确认保留基础种子。
func mergePortraitEngagementSeed(base: PortraitEngagementSeed, bvid: String, aid: Int64, ownerMid: Int64, root: PortraitEngagementRootState?) -> PortraitEngagementSeed {
    guard let root = root, root.bvid == bvid, root.aid == aid, root.accountSessionMatches else { return base }
    var seed = base
    if root.likeStatusKnown { seed.isLiked = root.isLiked; seed.likeCount = root.likeCount }
    seed.likeStatusKnown = root.likeStatusKnown || seed.likeStatusKnown
    if root.followStatusKnown && root.ownerMid == ownerMid { seed.isFollowing = root.isFollowing }
    seed.followStatusKnown = seed.followStatusKnown || (root.followStatusKnown && root.ownerMid == ownerMid)
    seed.relationshipStatusKnown = root.relationshipStatusKnown || seed.relationshipStatusKnown
    if root.relationshipStatusKnown {
        seed.isFavorited = root.isFavorited; seed.favoriteCount = root.favoriteCount; seed.isDisliked = root.isDisliked; seed.coinCount = root.coinCount; seed.totalCoinCount = root.totalCoinCount
    }
    return seed
}