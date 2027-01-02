import Foundation

/// 上游 bangumi/ui/player/BangumiPlayerContent.kt 的 Swift 对照：番剧播放内容（4 种展示模式与默认配置、下载进度 -1 未知哨兵与回复分享上下文）。
enum BangumiPlayerContentModeSpec: String, Equatable {
    case tabs
    case introduction
    case comments
    case commentOverlay
}

struct BangumiPlayerContentConfigSpec: Equatable {
    var contentMode: BangumiPlayerContentModeSpec = .tabs
    var isLargeScreenLayout: Bool = false
    var isVideoPlaying: Bool = false
    var handleCommentFeedback: Bool = true
    var currentVideoPositionMs: Int64 = 0
    var danmakuEnabled: Bool = false
    var showDanmakuActions: Bool = false
    var currentEpisodeDownloadProgress: Float = -1
    var isLiked: Bool = false
    var likeStatusKnown: Bool = false
    var coinCount: Int = 0
    var isFavorited: Bool? = nil
    var inWatchLater: Bool? = nil
    var watchLaterBusy: Bool = false
    var tripleInProgress: Bool = false
}

struct BangumiReplyShareContextSpec: Equatable {
    let episodeId: Int64
    let title: String
    let cover: String
}

func isBangumiDownloadProgressKnownSpec(_ progress: Float) -> Bool {
    progress >= 0
}

func makeBangumiReplyShareContextSpec(episodeId: Int64, detailTitle: String, episodeCover: String) -> BangumiReplyShareContextSpec {
    BangumiReplyShareContextSpec(episodeId: episodeId, title: detailTitle, cover: episodeCover)
}