import Foundation

/// 上游 video/player/PlaybackService.kt 的 Swift 对照：播放服务前台通知（通知缺失回退、START/MEDIA_CONTROL 触发刷新、旧 startId 停止与频道 ID）。
let PLAYBACK_SERVICE_CHANNEL_ID = "mini_player_channel"

struct PlaybackServiceSpec: Equatable {
    var shouldStartForegroundWithFallback: Bool
    var shouldRefreshForeground: Bool
    var shouldStopForStartId: Bool
    var isForegroundStarted: Bool
    var action: String?
}

func resolvePlaybackServiceSpec(action: String?, hasPrimaryNotification: Bool, isForegroundStarted: Bool, stopStartId: Int, latestHandledStartId: Int) -> PlaybackServiceSpec {
    let refresh = action == "ACTION_START_FOREGROUND" || action == "ACTION_MEDIA_CONTROL"
    let stop = stopStartId <= latestHandledStartId
    return PlaybackServiceSpec(shouldStartForegroundWithFallback: !hasPrimaryNotification, shouldRefreshForeground: refresh, shouldStopForStartId: stop, isForegroundStarted: isForegroundStarted, action: action)
}

func resolvePlaybackNotificationChannelId() -> String { PLAYBACK_SERVICE_CHANNEL_ID }