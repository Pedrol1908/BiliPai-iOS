import Foundation

/// 上游 video/screen/VideoDetailDownloadOverlayAdapter.kt 的 Swift 对照：详情下载浮层适配（视频/音频/封面/字幕/弹幕下载项、登录门槛、清晰度与重复下载禁用）。
struct VideoDetailDownloadActionSpec: Equatable {
    var kind: String
    var enabled: Bool
    var unavailableReason: String?
}

struct VideoDetailDownloadOverlayAdapterSpec: Equatable {
    var actions: [VideoDetailDownloadActionSpec]
    var requiresLogin: Bool
    var canBatchDownload: Bool
    var showsQualityPicker: Bool
}

func resolveVideoDetailDownloadOverlayAdapterSpec(hasVideoUrl: Bool, hasAudioUrl: Bool, hasCover: Bool, hasSubtitles: Bool, hasDanmaku: Bool, loggedIn: Bool, alreadyDownloaded: Bool) -> VideoDetailDownloadOverlayAdapterSpec {
    let loginReason = loggedIn ? nil : "登录后可下载"
    func make(_ kind: String, _ available: Bool) -> VideoDetailDownloadActionSpec {
        let reason: String? = !available ? "暂无可用资源" : loginReason
        return VideoDetailDownloadActionSpec(kind: kind, enabled: available && loggedIn && !alreadyDownloaded, unavailableReason: alreadyDownloaded ? "已下载" : reason)
    }
    let actions = [make("VIDEO", hasVideoUrl), make("AUDIO", hasAudioUrl), make("COVER", hasCover), make("SUBTITLE", hasSubtitles), make("DANMAKU", hasDanmaku)]
    return VideoDetailDownloadOverlayAdapterSpec(actions: actions, requiresLogin: !loggedIn, canBatchDownload: loggedIn && !alreadyDownloaded, showsQualityPicker: hasVideoUrl && loggedIn)
}