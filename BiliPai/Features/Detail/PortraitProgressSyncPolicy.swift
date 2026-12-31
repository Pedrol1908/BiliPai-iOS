import Foundation

/// 上游 PortraitProgressSyncPolicy.kt 的 Swift 对照：竖屏进度同步主体匹配、待提交 seek 保持与显示位置。
enum PortraitProgressSyncPolicy {
    static let pendingSeekToleranceMs: Int64 = 500

    static func shouldApplyPortraitProgressSync(snapshotBvid: String?, snapshotCid: Int64, currentBvid: String?, currentCid: Int64) -> Bool {
        guard let snapshotBvid, !snapshotBvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              let currentBvid, !currentBvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return false }
        if snapshotBvid != currentBvid { return false }
        if snapshotCid <= 0 || currentCid <= 0 { return true }
        return snapshotCid == currentCid
    }

    static func shouldHoldPortraitSeekUIPosition(playerPositionMs: Int64, pendingSeekPositionMs: Int64?, toleranceMs: Int64 = pendingSeekToleranceMs) -> Bool {
        PlaybackTransitionPolicy.shouldHoldPlaybackTransitionPosition(playerPositionMs: playerPositionMs, transitionPositionMs: pendingSeekPositionMs, toleranceMs: toleranceMs)
    }

    static func resolvePortraitCommittedSeekPosition(requestedPositionMs: Int64, durationMs: Int64) -> Int64 {
        let requested = max(requestedPositionMs, 0)
        let duration = max(durationMs, 0)
        return duration > 0 ? min(requested, duration) : requested
    }

    static func resolvePortraitDisplayedProgressPosition(playerPositionMs: Int64, localSeekPositionMs: Int64, pendingSeekPositionMs: Int64?) -> Int64 {
        let resolved = PlaybackTransitionPolicy.resolveDisplayedPlaybackTransitionPosition(playerPositionMs: playerPositionMs, transitionPositionMs: pendingSeekPositionMs)
        return resolved == playerPositionMs ? playerPositionMs : localSeekPositionMs
    }
}