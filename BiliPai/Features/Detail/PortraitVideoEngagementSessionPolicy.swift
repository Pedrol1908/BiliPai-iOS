import Foundation

/// 上游 video/ui/pager/PortraitVideoEngagementSession.kt 的 Swift 对照：竖屏互动会话（BV/AV 身份校验、强制关系刷新清三项已知、6 种互动动作与收藏夹原选/新选集合）。
enum PortraitEngagementActionSpec: String, Equatable, CaseIterable {
    case like = "LIKE", follow = "FOLLOW", dislike = "DISLIKE", favorite = "FAVORITE", coin = "COIN", triple = "TRIPLE"
}

struct PortraitEngagementSubjectSpec: Equatable {
    var bvid: String
    var aid: Int64
    var cid: Int64
    var ownerMid: Int64
    var title: String
    var coverUrl: String
    var isRepost: Bool
    var durationMs: Int64
}

func resolvePortraitEngagementSubjectSpec(requestedBvid: String, requestedAid: Int64, requestedCid: Int64, requestedDurationMs: Int64, infoBvid: String, infoAid: Int64, infoOwnerMid: Int64, infoTitle: String, infoCoverUrl: String, infoIsRepost: Bool, pageDurationsMs: [Int64: Int64]) -> PortraitEngagementSubjectSpec? {
    guard infoAid > 0 else { return nil }
    if !requestedBvid.isEmpty && infoBvid != requestedBvid { return nil }
    if requestedBvid.isEmpty && infoAid != requestedAid { return nil }
    if requestedAid > 0 && infoAid != requestedAid { return nil }
    let duration = pageDurationsMs[requestedCid] ?? requestedDurationMs
    return PortraitEngagementSubjectSpec(bvid: requestedBvid, aid: infoAid, cid: requestedCid, ownerMid: infoOwnerMid, title: infoTitle, coverUrl: infoCoverUrl, isRepost: infoIsRepost, durationMs: duration)
}

struct PortraitFavoriteFoldersSpec: Equatable {
    var visible: Bool
    var loading: Bool
    var saving: Bool
    var folderIds: [Int64]
    var original: Set<Int64>
    var selected: Set<Int64>

    var hasUnsavedChanges: Bool { selected != original }
}

func resolveForcedPortraitEngagementSeedKnownFlags(forceRefresh: Bool) -> (relationshipKnown: Bool, likeKnown: Bool, followKnown: Bool) {
    forceRefresh ? (false, false, false) : (true, true, true)
}