import Foundation

/// 上游 PlaybackAncillaryTaskPolicy.kt 的 Swift 对照：在线人数刷新/播放心跳发送与快照节流。
struct PlaybackHeartbeatSnapshot: Equatable { let playedTimeSec: Int64; let realPlayedTimeSec: Int64 }

enum PlaybackAncillaryTaskPolicy {
    static func shouldRefreshOnlineCount(showOnlineCountEnabled: Bool, isInBackground: Bool, currentBvid: String, currentCid: Int64) -> Bool {
        showOnlineCountEnabled && !isInBackground && !currentBvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && currentCid > 0
    }

    static func shouldSendPlaybackHeartbeat(isPlaying: Bool, isInBackground: Bool, currentBvid: String, currentCid: Int64) -> Bool {
        isPlaying && !isInBackground && !currentBvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && currentCid > 0
    }

    static func shouldSendInitialPlaybackHeartbeat(isActivelyPlaying: Bool, isInBackground: Bool, currentBvid: String, currentCid: Int64) -> Bool {
        isActivelyPlaying && !isInBackground && !currentBvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && currentCid > 0
    }

    static func resolveSessionStartTsSec(existingStartTsSec: Int64, nowEpochSec: Int64) -> Int64 {
        existingStartTsSec > 0 ? existingStartTsSec : max(nowEpochSec, 0)
    }

    static func resolveSnapshot(currentPositionMs: Int64, accumulatedPlayMs: Int64, activePlayStartElapsedMs: Int64?, nowElapsedMs: Int64) -> PlaybackHeartbeatSnapshot {
        let safeAccumulated = max(accumulatedPlayMs, 0)
        let activePlayMs: Int64
        if let start = activePlayStartElapsedMs, start > 0 { activePlayMs = max(nowElapsedMs - start, 0) } else { activePlayMs = 0 }
        return PlaybackHeartbeatSnapshot(playedTimeSec: max(currentPositionMs, 0) / 1000, realPlayedTimeSec: (safeAccumulated + activePlayMs) / 1000)
    }

    static func shouldFlushSnapshot(hasStartedPlayback: Bool, currentBvid: String, currentCid: Int64, snapshot: PlaybackHeartbeatSnapshot, lastReportedSnapshot: PlaybackHeartbeatSnapshot?) -> Bool {
        if !hasStartedPlayback || currentBvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || currentCid <= 0 || (snapshot.playedTimeSec <= 0 && lastReportedSnapshot == nil) { return false }
        guard let last = lastReportedSnapshot else { return true }
        return snapshot.playedTimeSec != last.playedTimeSec || snapshot.realPlayedTimeSec > last.realPlayedTimeSec
    }
}