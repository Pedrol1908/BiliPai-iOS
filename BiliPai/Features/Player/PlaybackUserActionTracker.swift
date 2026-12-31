import Foundation

/// 上游 PlaybackUserActionTracker.kt 的 Swift 对照：播放/暂停用户动作是否已生效与是否收到响应判定（Player 绑定由 AVPlayer 层实现）。
enum PlaybackUserActionType: Equatable { case play, pause }

struct PendingPlaybackUserAction: Equatable {
    let type: PlaybackUserActionType
    let requestedAtMs: Int64
    let initialPlaybackState: Int
    let initialPlayWhenReady: Bool
    let initialIsPlaying: Bool
    let initialPositionMs: Int64
}

private let PLAYER_STATE_BUFFERING = 2

func hasPlaybackUserActionReceivedResponse(action: PendingPlaybackUserAction, playbackState: Int, playWhenReady: Bool, isPlaying: Bool, currentPositionMs: Int64) -> Bool {
    switch action.type {
    case .play:
        return playWhenReady || isPlaying || playbackState == PLAYER_STATE_BUFFERING || playbackState != action.initialPlaybackState
    case .pause:
        return !playWhenReady || !isPlaying || currentPositionMs != action.initialPositionMs
    }
}

func hasPlaybackAlreadyReachedUserIntent(playbackState: Int, playWhenReady: Bool, isPlaying: Bool, type: PlaybackUserActionType) -> Bool {
    switch type {
    case .play: return isPlaying || (playWhenReady && playbackState == PLAYER_STATE_BUFFERING)
    case .pause: return !playWhenReady && !isPlaying
    }
}