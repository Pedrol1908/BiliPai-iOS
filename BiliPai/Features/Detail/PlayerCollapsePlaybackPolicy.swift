import Foundation

/// 上游 video/screen/PlayerCollapsePlaybackEffect.kt 的 Swift 对照：收起/展开播放器时的自动暂停与恢复，手势代次防止迟到恢复。
enum PlayerCollapsePlaybackAction: String, Equatable { case none, pause, resume }

struct PlayerCollapsePlaybackState: Equatable {
    var gestureGeneration: Int = 0
    var autoPaused: Bool = false
    var timerVersion: Int = 0
    var timerPauseVersion: Int = 0

    mutating func onPlayWhenReadyChanged(playWhenReady: Bool) {
        gestureGeneration += 1
        if playWhenReady { autoPaused = false }
    }

    mutating func onMediaItemTransition() {
        autoPaused = false
        gestureGeneration += 1
    }

    mutating func onSettled(isCollapsed: Bool, isPlaying: Bool, playWhenReady: Bool, isEnded: Bool, autoPauseEnabled: Bool) -> PlayerCollapsePlaybackAction {
        if !isCollapsed && autoPauseEnabled && autoPaused && !playWhenReady && !isEnded && timerVersion == timerPauseVersion {
            autoPaused = false
            return .resume
        }
        if PlayerCollapseAutoPausePolicy.shouldAutoPauseOnPlayerCollapse(autoPauseEnabled: autoPauseEnabled, isPlayerCollapsed: isCollapsed, isPlaying: isPlaying) {
            timerPauseVersion = timerVersion
            autoPaused = true
            return .pause
        }
        return .none
    }
}

func resolvePlayerCollapsePlaybackAction(state: inout PlayerCollapsePlaybackState, isCollapsed: Bool, isPlaying: Bool, playWhenReady: Bool, isEnded: Bool, autoPauseEnabled: Bool) -> PlayerCollapsePlaybackAction {
    state.onSettled(isCollapsed: isCollapsed, isPlaying: isPlaying, playWhenReady: playWhenReady, isEnded: isEnded, autoPauseEnabled: autoPauseEnabled)
}