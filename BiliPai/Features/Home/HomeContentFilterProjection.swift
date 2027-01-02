import Foundation

/// 上游 home/HomeContentFilterProjection.kt 的 Swift 对照：首页分类内容过滤（推荐屏蔽词优先、直播屏蔽与关注直播豁免）、移除计数与指纹通知门控。
enum HomeFilterCategory: Int, Equatable {
    case recommend = 0
    case popular = 1
    case anime = 2
    case dynamic = 3
    case follow = 4
}

struct HomeRecommendationBlockRules: Equatable {
    var titleKeywords: [String] = []
    var upNameKeywords: [String] = []

    func firstMatch(title: String, ownerName: String) -> (reason: String, rule: String)? {
        let lowerTitle = title.lowercased()
        for rule in titleKeywords {
            let trimmed = rule.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if !trimmed.isEmpty && lowerTitle.contains(trimmed) { return ("TITLE", rule) }
        }
        let lowerOwner = ownerName.lowercased()
        for rule in upNameKeywords {
            let trimmed = rule.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if !trimmed.isEmpty && lowerOwner.contains(trimmed) { return ("UP", rule) }
        }
        return nil
    }
}

struct HomeFilterVideoItem: Equatable {
    let bvid: String
    let title: String
    let ownerName: String
    let uid: Int64

    init(bvid: String, title: String = "", ownerName: String = "", uid: Int64 = 0) {
        self.bvid = bvid
        self.title = title
        self.ownerName = ownerName
        self.uid = uid
    }
}

struct HomeFilterContent: Equatable {
    var videos: [HomeFilterVideoItem]
    var liveRooms: [LiveFilterRoomItem]
    var followedLiveRooms: [LiveFilterRoomItem]

    init(videos: [HomeFilterVideoItem] = [], liveRooms: [LiveFilterRoomItem] = [], followedLiveRooms: [LiveFilterRoomItem] = []) {
        self.videos = videos
        self.liveRooms = liveRooms
        self.followedLiveRooms = followedLiveRooms
    }
}

struct HomeContentFilterRules: Equatable {
    var keywordFilteringEnabled: Bool = false
    var recommendationBlocks: HomeRecommendationBlockRules = HomeRecommendationBlockRules()
    var liveRules: LiveFilterSnapshot = LiveFilterSnapshot()
    var blockedMids: Set<Int64> = []
}

/// 标题与 UP 名快捷名单都按字面量匹配，并跟随内容过滤插件开关；否则交给通用 keepsVideo 规则。
func shouldKeepHomeVideo(_ video: HomeFilterVideoItem, category: HomeFilterCategory, rules: HomeContentFilterRules, keepVideo: (HomeFilterVideoItem, HomeFilterCategory) -> Bool) -> Bool {
    if category == .recommend && rules.keywordFilteringEnabled {
        if rules.recommendationBlocks.firstMatch(title: video.title, ownerName: video.ownerName) != nil { return false }
    }
    return keepVideo(video, category)
}

/// 返回过滤后的分类内容、本分类移除数（视频+推荐直播+关注直播）以及用于变更通知的指纹（31 进制：ordinal、catRemoved、原视频数）。
func filterHomeCategoryContent(content: HomeFilterContent, category: HomeFilterCategory, rules: HomeContentFilterRules, keepVideo: (HomeFilterVideoItem, HomeFilterCategory) -> Bool) -> (content: HomeFilterContent, removed: Int, fingerprint: Int) {
    let filteredVideos = content.videos.filter { shouldKeepHomeVideo($0, category: category, rules: rules, keepVideo: keepVideo) }
    let filteredLiveRooms = content.liveRooms.filter { room in
        if rules.blockedMids.contains(room.uid) { return false }
        if rules.liveRules.liveBlockMatch(title: room.title, upName: room.uname, areaName: room.areaName, parentAreaName: room.parentAreaName) != nil { return false }
        return true
    }
    let filteredFollowedLiveRooms = content.followedLiveRooms.filter { !rules.blockedMids.contains($0.uid) }
    let removedVideos = max(content.videos.count - filteredVideos.count, 0)
    let removedLiveRooms = max(content.liveRooms.count - filteredLiveRooms.count, 0)
    let removedFollowedLiveRooms = max(content.followedLiveRooms.count - filteredFollowedLiveRooms.count, 0)
    let catRemoved = removedVideos + removedLiveRooms + removedFollowedLiveRooms
    var fingerprint = 1
    if catRemoved > 0 {
        fingerprint = 31 &* fingerprint &+ category.rawValue
        fingerprint = 31 &* fingerprint &+ catRemoved
        fingerprint = 31 &* fingerprint &+ content.videos.count
    }
    let projected = HomeFilterContent(videos: filteredVideos, liveRooms: filteredLiveRooms, followedLiveRooms: filteredFollowedLiveRooms)
    return (projected, catRemoved, fingerprint)
}

func shouldNotifyHomeFilteredRemoval(totalRemoved: Int, fingerprint: Int, lastNotifiedRemovedCount: Int, lastNotifiedRemovedFingerprint: Int) -> Bool {
    totalRemoved > 0 && (totalRemoved != lastNotifiedRemovedCount || fingerprint != lastNotifiedRemovedFingerprint)
}