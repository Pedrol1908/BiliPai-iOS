import Foundation

/// 上游 video/screen/VideoDetailPlaybackSessionEffects.kt 的 Swift 对照：播放器 Toast 路由（恢复提示/点赞公告/2 秒弹窗）与本地弹幕回执归属校验。
enum PlayerToastPresentation: Equatable {
    case playbackResume, likeFeedback, popup
}

struct PlayerToastMessage: Equatable {
    let mediaKey: String?
    let presentation: PlayerToastPresentation
    let message: String
}

enum VideoDetailToastRoute: Equatable {
    case drop
    case resumeMessage
    case likeBulletin
    case popup(durationMs: Int64)
}

func resolveVideoDetailToastRoute(message: PlayerToastMessage, currentMediaKey: String?, hasBulletin: Bool) -> VideoDetailToastRoute {
    if let key = message.mediaKey, key != currentMediaKey { return .drop }
    if message.presentation == .playbackResume { return .resumeMessage }
    if message.presentation == .likeFeedback && hasBulletin { return .likeBulletin }
    return .popup(durationMs: 2_000)
}

func shouldApplyDanmakuSentEvent(eventCid: Int64, eventAccount: String, currentCid: Int64?, currentAccount: String) -> Bool {
    guard let currentCid else { return false }
    return eventCid == currentCid && eventAccount == currentAccount
}