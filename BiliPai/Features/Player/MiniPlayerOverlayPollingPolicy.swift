import Foundation

/// 上游 MiniPlayerOverlayPollingPolicy.kt 的 Swift 对照：迷你播放器进度轮询条件与间隔。
enum MiniPlayerOverlayPollingPolicy {
    static func shouldPollMiniPlayerProgress(playerExists: Bool, hostLifecycleStarted: Bool, isMiniMode: Bool, isActive: Bool, isLiveMode: Bool = false) -> Bool {
        if isLiveMode { return false }
        return playerExists && hostLifecycleStarted && isMiniMode && isActive
    }

    static func resolveMiniPlayerPollingIntervalMs(isPlaying: Bool) -> Int64 {
        isPlaying ? 500 : 1000
    }
}