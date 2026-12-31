import Foundation

/// 上游 video/screen/VideoNavigationCidPolicy.kt 的 Swift 对照：视频导航选项键、全屏/横竖屏意图、目标 CID 与封面解析。
let VIDEO_NAV_TARGET_CID_KEY = "video_nav_target_cid"
let VIDEO_NAV_COVER_URL_KEY = "video_nav_cover_url"
let VIDEO_NAV_FROM_RECOMMENDATION_KEY = "video_nav_from_recommendation"
let VIDEO_NAV_START_FULLSCREEN_KEY = "video_nav_start_fullscreen"
let VIDEO_NAV_IS_VERTICAL_KEY = "video_nav_is_vertical"

struct VideoNavigationOptions: Equatable {
    var targetCid: Int64 = 0
    var coverUrl: String? = nil
    var startInFullscreen: Bool = false
    var isVertical: Bool? = nil
    var fromRecommendation: Bool = false

    init(targetCid: Int64 = 0, coverUrl: String? = nil, startInFullscreen: Bool = false, isVertical: Bool? = nil, fromRecommendation: Bool = false) {
        self.targetCid = targetCid
        self.coverUrl = coverUrl
        self.startInFullscreen = startInFullscreen
        self.isVertical = isVertical
        self.fromRecommendation = fromRecommendation
    }
}

func resolveVideoNavigationStartInFullscreen(_ options: VideoNavigationOptions?) -> Bool {
    options?.startInFullscreen == true
}

func resolveVideoNavigationIsVertical(_ options: VideoNavigationOptions?) -> Bool? {
    options?.isVertical
}

func buildVideoNavigationOptions(base: VideoNavigationOptions? = nil, targetCid: Int64 = 0, coverUrl: String? = nil, startInFullscreen: Bool = false, isVertical: Bool? = nil, fromRecommendation: Bool = false) -> VideoNavigationOptions? {
    let normalizedCover = coverUrl?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    if targetCid <= 0 && normalizedCover.isEmpty && !startInFullscreen && isVertical == nil && !fromRecommendation {
        return base
    }
    var result = base ?? VideoNavigationOptions()
    if targetCid > 0 { result.targetCid = targetCid }
    if !normalizedCover.isEmpty { result.coverUrl = normalizedCover }
    if startInFullscreen { result.startInFullscreen = true }
    if let isVertical { result.isVertical = isVertical }
    if fromRecommendation { result.fromRecommendation = true }
    return result
}

struct VideoNavigationRelatedVideo: Equatable {
    let bvid: String
    let cid: Int64
    let pic: String
}

struct VideoNavigationSeasonEpisode: Equatable {
    let bvid: String
    let cid: Int64
    let cover: String
}

struct VideoNavigationSeasonSection: Equatable {
    let episodes: [VideoNavigationSeasonEpisode]
}

struct VideoNavigationUgcSeason: Equatable {
    let sections: [VideoNavigationSeasonSection]
}

func resolveNavigationTargetCoverUrl(targetBvid: String, relatedVideos: [VideoNavigationRelatedVideo] = [], ugcSeason: VideoNavigationUgcSeason? = nil, targetCid: Int64 = 0) -> String {
    let normalizedBvid = targetBvid.trimmingCharacters(in: .whitespacesAndNewlines)
    if normalizedBvid.isEmpty { return "" }
    let episodes = ugcSeason?.sections.flatMap { $0.episodes } ?? []
    if let episode = episodes.first(where: { $0.bvid == normalizedBvid && (targetCid <= 0 || $0.cid == targetCid || $0.cid <= 0) }) {
        let seasonCover = episode.cover.trimmingCharacters(in: .whitespacesAndNewlines)
        if !seasonCover.isEmpty { return seasonCover }
    }
    if let related = relatedVideos.first(where: { $0.bvid == normalizedBvid }) {
        return related.pic.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    return ""
}

func resolveNavigationTargetCid(targetBvid: String, explicitCid: Int64, relatedVideos: [VideoNavigationRelatedVideo] = [], ugcSeason: VideoNavigationUgcSeason? = nil) -> Int64 {
    if explicitCid > 0 { return explicitCid }
    if targetBvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return 0 }
    if let related = relatedVideos.first(where: { $0.bvid == targetBvid }), related.cid > 0 { return related.cid }
    let episodes = ugcSeason?.sections.flatMap { $0.episodes } ?? []
    if let episode = episodes.first(where: { $0.bvid == targetBvid }), episode.cid > 0 { return episode.cid }
    return 0
}