import Foundation

/// 上游 bangumi/BangumiCardTransition.kt 的 Swift 对照：番剧卡片/剧集封面打开播放页的来源快照目标与非玻璃列表回调保留。
struct BangumiEpisodeCardInput: Equatable {
    var id: Int64 = 0
    var aid: Int64 = 0
    var from: String = ""
    var playable: Bool = false
    var episodeCanView: Bool = false
}

struct BangumiPlaybackTarget: Equatable {
    var seasonId: Int64
    var epId: Int64
    var preferredAid: Int64? = nil
    var isCourse: Bool = false
}

func resolveBangumiCardPlaybackTarget(seasonId: Int64, epId: Int64 = 0) -> BangumiPlaybackTarget {
    BangumiPlaybackTarget(seasonId: seasonId, epId: epId)
}

func resolveBangumiEpisodePlaybackTarget(seasonId: Int64, episode: BangumiEpisodeCardInput) -> BangumiPlaybackTarget {
    BangumiPlaybackTarget(seasonId: seasonId, epId: episode.id, preferredAid: episode.aid, isCourse: episode.from.lowercased() == "pugv" || episode.playable || episode.episodeCanView)
}

func shouldEnableBangumiCardTransition(hasTarget: Bool) -> Bool { hasTarget }