import Foundation

/// 上游 video/screen/CollapsedPlayerControls.kt 的 Swift 对照：折叠播放器动作判定（重播/暂停/继续/立即播放）与叠加层播放态。
enum CollapsedPlayerAction: Equatable {
    case pause, resume, replay, start

    var label: String {
        switch self {
        case .pause: return "正在播放"
        case .resume: return "继续播放"
        case .replay: return "重播"
        case .start: return "立即播放"
        }
    }
}

let PLAYER_STATE_IDLE = 1
let PLAYER_STATE_ENDED = 4

func resolveOverlayPlaybackButtonPlayingState(isPlaying: Bool, playWhenReady: Bool, playbackState: Int) -> Bool {
    if playbackState == PLAYER_STATE_ENDED || playbackState == PLAYER_STATE_IDLE { return false }
    return isPlaying || playWhenReady
}

func resolveCollapsedPlayerAction(isPlaying: Bool, playWhenReady: Bool, playbackState: Int, positionMs: Int64) -> CollapsedPlayerAction {
    if playbackState == PLAYER_STATE_ENDED { return .replay }
    if resolveOverlayPlaybackButtonPlayingState(isPlaying: isPlaying, playWhenReady: playWhenReady, playbackState: playbackState) { return .pause }
    if positionMs > 0 { return .resume }
    return .start
}

func shouldRestoreCollapseBeforePlaying(action: CollapsedPlayerAction) -> Bool {
    action != .pause
}