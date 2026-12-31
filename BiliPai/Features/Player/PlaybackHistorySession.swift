import Foundation

/// 上游 PlaybackHistorySession.kt 的 Swift 对照：仅在绑定媒体真正开始播放后才允许写入历史。
struct PlaybackHistoryProgress: Equatable {
    let bvid: String
    let cid: Int64
    let positionMs: Int64
    let durationMs: Int64
}

final class PlaybackHistorySession {
    private var bvid = ""
    private var cid: Int64 = 0
    private var started = false

    func boundMedia() -> (String, Int64)? {
        !bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && cid > 0 ? (bvid, cid) : nil
    }

    func bindMedia(bvid: String, cid: Int64, preserveStarted: Bool = false) {
        if preserveStarted && self.bvid == bvid && self.cid == cid { return }
        self.bvid = bvid
        self.cid = cid
        started = false
    }

    func onIsPlayingChanged(isPlaying: Bool) {
        if isPlaying && !bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && cid > 0 { started = true }
    }

    func isBoundTo(bvid: String, cid: Int64) -> Bool {
        !bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && cid > 0 && self.bvid == bvid && self.cid == cid
    }

    func canWriteHistory(bvid: String, cid: Int64) -> Bool {
        started && isBoundTo(bvid: bvid, cid: cid)
    }

    func captureProgress(bvid: String, cid: Int64, positionMs: Int64, durationMs: Int64, playbackEnded: Bool) -> PlaybackHistoryProgress? {
        guard canWriteHistory(bvid: bvid, cid: cid), durationMs > 0 else { return nil }
        return PlaybackHistoryProgress(bvid: bvid, cid: cid, positionMs: playbackEnded ? durationMs : max(positionMs, 0), durationMs: durationMs)
    }
}