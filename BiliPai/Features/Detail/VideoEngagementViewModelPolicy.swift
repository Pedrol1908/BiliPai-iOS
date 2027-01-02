import Foundation

/// 上游 video/viewmodel/VideoEngagementViewModel.kt 的 Swift 对照：视频互动状态（账号作用域相等判定、种子默认值、authoritativeSnapshot 需关系已知且 aid>0/bvid 非空、followingMids 随关注态单元素）。
struct VideoEngagementSeedSpec: Equatable {
    var isLoggedIn: Bool = false
    var isVip: Bool = false
    var isFollowing: Bool = false
    var isFavorited: Bool = false
    var isLiked: Bool = false
    var likeStatusKnown: Bool = false
    var followStatusKnown: Bool = false
    var relationshipStatusKnown: Bool = false
    var isDisliked: Bool = false
    var likeCount: Int = 0
    var coinCount: Int = 0
    var totalCoinCount: Int = 0
    var favoriteCount: Int = 0
    var isInWatchLater: Bool = false
    var isRepost: Bool = false
    var followingMids: Set<Int64> = []
}

func resolveVideoEngagementAuthoritativeSnapshotSpec(relationshipStatusKnown: Bool, isLoggedIn: Bool, isVip: Bool, isLiked: Bool, likeStatusKnown: Bool, isFollowing: Bool, followStatusKnown: Bool, isDisliked: Bool, isFavorited: Bool, likeCount: Int, favoriteCount: Int, coinCount: Int, totalCoinCount: Int, isInWatchLater: Bool, isRepost: Bool, ownerAid: Int64, ownerBvid: String, ownerMid: Int64) -> VideoEngagementSeedSpec? {
    if !relationshipStatusKnown || ownerAid <= 0 || ownerBvid.isEmpty { return nil }
    return VideoEngagementSeedSpec(isLoggedIn: isLoggedIn, isVip: isVip, isFollowing: isFollowing, isFavorited: isFavorited, isLiked: isLiked, likeStatusKnown: likeStatusKnown, followStatusKnown: followStatusKnown, relationshipStatusKnown: true, isDisliked: isDisliked, likeCount: likeCount, coinCount: coinCount, totalCoinCount: totalCoinCount, favoriteCount: favoriteCount, isInWatchLater: isInWatchLater, isRepost: isRepost, followingMids: isFollowing ? [ownerMid] : [])
}

func matchesVideoEngagementAccountSpec(markerSessionId: String, currentSessionId: String) -> Bool {
    markerSessionId == currentSessionId
}

let VIDEO_ACTION_INDICATOR_NAMES: [String] = ["DISLIKE", "SHARE", "COIN"]