import Foundation

/// 上游 video/ui/components/PlaybackHttp3Notice.kt 的 Swift 对照：HTTP/3 首次提示的焦点门控、700ms 延迟与 1800ms 展示时长。
let PLAYBACK_HTTP3_NOTICE_DELAY_MS: Int64 = 700
let PLAYBACK_HTTP3_NOTICE_VISIBLE_MS: Int64 = 1_800

func shouldConsiderPlaybackHttp3Notice(enabled: Bool, isWindowFocused: Bool) -> Bool {
    enabled && isWindowFocused
}

func shouldClaimPlaybackHttp3Notice(http3Observed: Bool, alreadyShown: Bool) -> Bool {
    http3Observed && !alreadyShown
}