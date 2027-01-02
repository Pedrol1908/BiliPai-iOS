import Foundation

/// 上游 audio/screen/AudioNowPlayingBar.kt 的 Swift 对照：音频正在播放条（封面抓帧超时 500ms、状态含 bvid/cid/标题/艺人/播放态/倍速 1、按 bvid+url+尺寸缓存单张 FILL 封面）。
let NOW_PLAYING_CAPTURE_TIMEOUT_MILLIS: Int64 = 500

struct AudioNowPlayingBarStateSpec: Equatable {
    var bvid: String = ""
    var cid: Int64 = 0
    var title: String
    var artist: String
    var artistAvatarUrl: String = ""
    var isPlaying: Bool
    var playbackSpeed: Float = 1
}

func audioNowPlayingCoverCacheKeySpec(bvid: String, url: String, sizePx: Int) -> String {
    "\(bvid)|\(url)|\(sizePx)"
}

func resolveAudioNowPlayingBarPresenceSpec(isVisible: Boolean, hasCurrentTrack: Bool) -> Bool { isVisible && hasCurrentTrack }