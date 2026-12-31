import Foundation

/// 上游 VideoPlayerOverlayProgressState.kt 的 Swift 对照：播放器进度快照解析（结束态补齐时长）。
struct PlayerProgress: Equatable {
    var current: Int64 = 0
    var duration: Int64 = 0
    var buffered: Int64 = 0
}

enum VideoPlayerOverlayProgressPolicy {
    static let playerStateEnded = 4

    static func resolvePlayerProgressSnapshot(currentPositionMs: Int64, durationMs: Int64, bufferedPositionMs: Int64, playbackState: Int) -> PlayerProgress {
        let ended = playbackState == playerStateEnded && durationMs > 0
        return PlayerProgress(
            current: ended ? durationMs : max(currentPositionMs, 0),
            duration: max(durationMs, 0),
            buffered: ended ? durationMs : max(bufferedPositionMs, 0)
        )
    }
}