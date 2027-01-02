import Foundation

/// 上游 audio/player/BackgroundAudioService.kt 的 Swift 对照：后台音频服务（ACTION_PROMOTE、通知 5101/通道 background_audio、UA、7 个 IPC 动作、快照偏好键、暂停 30s 自停与 10 分钟断连回退窗口、结束时位置归零的关闭检查点与 mediaId bvid:0）。
let BACKGROUND_AUDIO_ACTION_PROMOTE = "bilipai.audio.PROMOTE"
let BACKGROUND_AUDIO_NOTIFICATION_ID = 5101
let BACKGROUND_AUDIO_CHANNEL_ID = "background_audio"
let BACKGROUND_AUDIO_USER_AGENT = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"
let BACKGROUND_AUDIO_PREFS_NAME = "background_audio"
let BACKGROUND_AUDIO_SNAPSHOT_PREF_KEY = "snapshot"
let BACKGROUND_AUDIO_PAUSE_STOP_SELF_MS: Int64 = 30_000
let BACKGROUND_AUDIO_BLUETOOTH_REWIND_WINDOW_MS: Int64 = 600_000
let BACKGROUND_AUDIO_IPC_ACTIONS: [String] = ["AUDIO_PREPARE", "AUDIO_COMMIT", "AUDIO_RETURN", "AUDIO_SNAPSHOT", "AUDIO_CLOSE", "AUDIO_TRANSPORT", "AUDIO_SLEEP_TIMER"]

struct AudioPlaybackCheckpointSpec: Equatable {
    let accountMid: Int64
    let bvid: String
    let cid: Int64
    let positionMs: Int64
}

func resolveBackgroundAudioMediaIdSpec(bvid: String) -> String {
    "\(bvid):0"
}

func makeBackgroundAudioShutdownCheckpointSpec(accountMid: Int64?, bvid: String, cid: Int64, positionMs: Int64, playbackEnded: Bool) -> AudioPlaybackCheckpointSpec {
    AudioPlaybackCheckpointSpec(accountMid: accountMid ?? 0, bvid: bvid, cid: cid, positionMs: playbackEnded ? 0 : positionMs)
}

func shouldExpandBackgroundTransferPagesSpec(sameSnapshot: Bool, indexAtOrAfterActive: Bool, entryMatchesQueue: Bool, pageCount: Int) -> Bool {
    sameSnapshot && indexAtOrAfterActive && entryMatchesQueue && pageCount > 1
}

func shouldApplyExpandedBackgroundQueueSpec(expandedQueueCount: Int, activeQueueCount: Int) -> Bool {
    expandedQueueCount != activeQueueCount
}