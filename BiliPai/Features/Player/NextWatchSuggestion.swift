import Foundation

/// 上游 NextWatchSuggestion.kt 的 Swift 对照：即将播完提示窗口与不可变下一集快照。
struct NextWatchSuggestion: Equatable {
    let sourceBvid: String
    let sourceCid: Int64
    let bvid: String
    let cid: Int64
    let title: String
    let cover: String
    let label: String
    var pageIndex: Int? = nil
    var playlistIndex: Int? = nil
}

enum NextWatchSuggestionPolicy {
    static func isNextWatchWindow(durationMs: Int64, positionMs: Int64) -> Bool {
        durationMs > 5000 && positionMs >= 0 && (durationMs - positionMs) >= 1 && (durationMs - positionMs) <= 5000
    }

    static func nextWatchRemainingSeconds(durationMs: Int64, positionMs: Int64) -> Int? {
        guard isNextWatchWindow(durationMs: durationMs, positionMs: positionMs) else { return nil }
        return Int((durationMs - positionMs + 999) / 1000)
    }
}