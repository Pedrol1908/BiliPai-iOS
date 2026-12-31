import Foundation

/// 上游 PlaybackOrderDisplayPolicy.kt 的 Swift 对照：播放完成行为显示标签（紧凑/完整）。
extension PlaybackCompletionBehavior {
    var displayLabel: String {
        switch self {
        case .stopAfterCurrent: return "播完暂停"
        case .playInOrder: return "顺序播放"
        case .repeatOne: return "单曲循环"
        case .loopPlaylist: return "列表循环"
        case .continueCurrentLogic: return "自动连播"
        }
    }
}

enum PlaybackOrderDisplayPolicy {
    static func resolvePlaybackOrderDisplayLabel(behavior: PlaybackCompletionBehavior, compact: Bool) -> String {
        if !compact { return behavior.displayLabel }
        switch behavior {
        case .stopAfterCurrent: return "暂停"
        case .playInOrder: return "顺播"
        case .repeatOne: return "单循"
        case .loopPlaylist: return "列循"
        case .continueCurrentLogic: return "连播"
        }
    }
}