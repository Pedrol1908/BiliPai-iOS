import Foundation

/// 上游 video/ui/pager/PortraitPlaybackHistory.kt 的 Swift 对照：竖屏分页提交的播放历史条目状态（隐私/账号隔离、首播时间、进度去重与失败回滚）。
struct PortraitPlaybackHistoryEntry: Equatable {
    let bvid: String
    let cid: Int64
    let aid: Int64
    let mediaId: String
    let account: String
    var startTsSec: Int64 = 0
    var lastSubmittedPositionMs: Int64? = nil
}

final class PortraitPlaybackHistoryState {
    private(set) var entry: PortraitPlaybackHistoryEntry?

    func bind(bvid: String, cid: Int64, aid: Int64, mediaId: String, account: String, privacyModeEnabled: Bool) {
        if privacyModeEnabled {
            entry = nil
            return
        }
        if let previous = entry, previous.mediaId == mediaId && previous.account == account { return }
        entry = PortraitPlaybackHistoryEntry(bvid: bvid, cid: cid, aid: aid, mediaId: mediaId, account: account)
    }

    func onPlaying(mediaId: String, isPlaying: Bool, nowSec: Int64) -> Bool {
        guard var current = entry, current.mediaId == mediaId else { return false }
        if isPlaying {
            if current.startTsSec == 0 { current.startTsSec = nowSec }
            entry = current
            return true
        }
        return false
    }

    func shouldFlush(currentMediaId: String, privacyModeEnabled: Bool, account: String) -> Bool {
        guard let current = entry else { return false }
        if privacyModeEnabled { return false }
        return current.mediaId == currentMediaId && account == current.account
    }

    func shouldSubmit(positionMs: Int64) -> Bool {
        entry?.lastSubmittedPositionMs != positionMs
}

    func markSubmitted(positionMs: Int64) {
        entry?.lastSubmittedPositionMs = positionMs
    }

    func clearSubmittedIfMatches(positionMs: Int64) {
        if entry?.lastSubmittedPositionMs == positionMs { entry?.lastSubmittedPositionMs = nil }
    }
}