import Foundation

/// 上游 video/screen/VideoDetailPlaybackErrorNotice.kt 的 Swift 对照：播放错误重试按钮可用性与文案选择。
enum VideoDetailPlaybackErrorKind: Equatable {
    case rateLimited, globalCooldown, playUrlEmpty, other
}

func resolvePlaybackErrorRetryAvailability(stateCanRetry: Bool, kind: VideoDetailPlaybackErrorKind) -> Bool {
    stateCanRetry || kind == .rateLimited || kind == .globalCooldown || kind == .playUrlEmpty
}

func resolvePlaybackErrorRetryTitle(kind: VideoDetailPlaybackErrorKind) -> String {
    switch kind {
    case .rateLimited: return "强制重试"
    case .globalCooldown: return "清除冷却重试"
    default: return "重试"
    }
}