import Foundation

/// 上游 live/LivePlayerScreen.kt 的 Swift 对照：直播播放页（30s 时钟刷新、7 种画面比例资源键映射、副标题统计优先/房间回退与时长文案、直播播放信号默认值）。
let LIVE_PLAYER_TAG = "LivePlayerScreen"
let LIVE_PLAYER_CLOCK_REFRESH_MS: Int64 = 30_000

struct LivePlayerSubtitleSpec: Equatable {
    let host: String
    let watched: String
    let rank: String
    let duration: String
}

struct LivePlaybackSignalsSpec: Equatable {
    var playing: Bool = false
    var playWhenReady: Bool = true
    var hasUnknownVideoSize: Bool = true
}

func resolveLiveAspectRatioLabelResourceSpec(ratio: String) -> String? {
    switch ratio {
    case "FIT": return "sm_live_ratio_fit"
    case "FILL": return "sm_live_ratio_fill"
    case "STRETCH": return "sm_live_ratio_stretch"
    case "FIT_WIDTH": return "sm_live_ratio_fit_width"
    case "FIT_HEIGHT": return "sm_live_ratio_fit_height"
    case "ORIGINAL": return "sm_live_ratio_original"
    case "SCALE_DOWN": return "sm_live_ratio_scale_down"
    default: return nil
    }
}

func resolveLivePlayerSubtitleSpec(host: String, statsWatched: String, statsRank: String, roomWatched: String, roomRank: String, durationText: String) -> LivePlayerSubtitleSpec {
    let watched = statsWatched.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? roomWatched : statsWatched
    let rank = statsRank.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? roomRank : statsRank
    return LivePlayerSubtitleSpec(host: host, watched: watched, rank: rank, duration: durationText)
}