import Foundation

/// 上游 HistoryPlaybackPolicy.kt 的 Swift 对照：历史播放 cid、续播位置与显示进度。
enum HistoryPlaybackPolicy {
    static func resolveHistoryPlaybackCid(clickedCid: Int64, historyCid: Int64?) -> Int64 {
        if let historyCid, historyCid > 0 { return historyCid }
        return max(clickedCid, 0)
    }

    static func resolveHistoryResumePositionMs(progressSec: Int?) -> Int64 {
        guard let progressSec, progressSec > 0 else { return 0 }
        return Int64(progressSec) * 1000
    }

    static func resolveHistoryDisplayProgress(serverProgressSec: Int, durationSec: Int, localPositionMs: Int64) -> Int {
        if localPositionMs > 0 && durationSec > 0 {
            return min(Int(localPositionMs / 1000), durationSec)
        }
        return max(serverProgressSec, 0)
    }
}