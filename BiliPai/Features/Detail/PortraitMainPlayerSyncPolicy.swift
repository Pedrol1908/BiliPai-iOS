import Foundation

/// 上游 PortraitMainPlayerSyncPolicy.kt 的 Swift 对照：竖屏/主播放器同步、退出恢复目标、进度提交节流与外部导航延迟恢复判定。
struct PortraitExitRestoreTarget: Equatable {
    let bvid: String
    let cid: Int64
}

enum PortraitMainPlayerSyncPolicy {
    static func shouldReloadMainPlayerAfterPortraitExit(snapshotBvid: String?, snapshotCid: Int64, currentBvid: String?, currentCid: Int64) -> Bool {
        guard let snapshotBvid, !snapshotBvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return false }
        guard let currentBvid, !currentBvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return true }
        if snapshotBvid != currentBvid { return true }
        if snapshotCid <= 0 || currentCid <= 0 { return false }
        return snapshotCid != currentCid
    }

    static func shouldPauseMainPlayerOnPortraitEnter(useSharedPlayer: Bool) -> Bool { !useSharedPlayer }

    static func resolvePortraitInitialPlayingBvid(useSharedPlayer: Bool, initialBvid: String) -> String? {
        useSharedPlayer ? initialBvid : nil
    }

    static func shouldMirrorPortraitProgressToMainPlayer(useSharedPlayer: Bool) -> Bool { !useSharedPlayer }

    static func shouldCommitPortraitProgressToDetailState(previousBvid: String?, previousCid: Int64, previousPositionMs: Int64, nextBvid: String, nextCid: Int64, nextPositionMs: Int64, positionCommitThresholdMs: Int64 = 1000) -> Bool {
        if !nextBvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && nextBvid != previousBvid { return true }
        if nextCid > 0 && nextCid != previousCid { return true }
        if previousPositionMs < 0 { return true }
        return abs(nextPositionMs - previousPositionMs) >= positionCommitThresholdMs
    }

    static func shouldExitPortraitForExternalNavigation(isPortraitFullscreen: Bool) -> Bool { isPortraitFullscreen }
    static func shouldExitPortraitForUserSpaceNavigation(isPortraitFullscreen: Bool) -> Bool { isPortraitFullscreen }
    static func shouldDeferPortraitRestoreUntilForegroundResume(isPortraitFullscreen: Bool, isExternalNavigation: Bool) -> Bool { isPortraitFullscreen && isExternalNavigation }
    static func shouldApplyDeferredPortraitRestoreOnResume(hasDeferredRestore: Bool, isPortraitFullscreen: Bool) -> Bool { hasDeferredRestore && !isPortraitFullscreen }

    static func shouldReplaceVideoDetailRouteAfterPortraitExit(routeBvid: String, portraitBvid: String) -> Bool {
        !routeBvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !portraitBvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && routeBvid != portraitBvid
    }

    static func resolvePortraitExitRestoreTarget(pendingMainReloadBvidAfterPortrait: String?, portraitPendingSelectionBvid: String?, portraitSyncSnapshotBvid: String?, portraitSyncSnapshotCid: Int64) -> PortraitExitRestoreTarget? {
        guard let targetBvid = pendingMainReloadBvidAfterPortrait ?? portraitPendingSelectionBvid ?? portraitSyncSnapshotBvid else { return nil }
        let targetCid = targetBvid == portraitSyncSnapshotBvid ? portraitSyncSnapshotCid : 0
        return PortraitExitRestoreTarget(bvid: targetBvid, cid: targetCid)
    }

    static func shouldResyncPortraitPagerOnUserSpaceReturn(pendingUserSpaceNavigation: Bool, expectedBvid: String, currentPlayingBvid: String?, currentPlayerMediaId: String?) -> Bool {
        if !pendingUserSpaceNavigation { return false }
        if expectedBvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return false }
        if currentPlayingBvid != expectedBvid { return true }
        let normalizedMediaId = (currentPlayerMediaId ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if normalizedMediaId.isEmpty { return true }
        return normalizedMediaId != expectedBvid
    }
}