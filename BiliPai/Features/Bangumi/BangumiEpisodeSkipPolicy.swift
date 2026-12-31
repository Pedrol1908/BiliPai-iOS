import Foundation

/// 上游 BangumiEpisodeSkipPolicy.kt 的 Swift 对照：片头/片尾跳过区间与动作判定。
enum BangumiEpisodeSkipKind: Equatable {
    case opening, ending
    var label: String { self == .opening ? "片头" : "片尾" }
}

struct BangumiSkipRange: Equatable { let start: Int64?; let end: Int64 }
struct BangumiEpisodeSkip: Equatable { let op: BangumiSkipRange?; let ed: BangumiSkipRange? }
struct BangumiEpisodeSkipAction: Equatable { let kind: BangumiEpisodeSkipKind; let seekToMs: Int64 }

enum BangumiEpisodeSkipPolicy {
    private static func resolveRange(_ range: BangumiSkipRange?, durationMs: Int64) -> ClosedRange<Int64>? {
        guard let range, let rawStart = range.start else { return nil }
        let start = max(rawStart, 0)
        let rawEnd = range.end
        let end = durationMs > 0 ? min(rawEnd, durationMs) : rawEnd
        return end > start ? start...end : nil
    }

    static func resolveBangumiEpisodeSkipAction(currentPositionMs: Int64, durationMs: Int64, skip: BangumiEpisodeSkip?, openingAlreadySkipped: Bool, endingAlreadySkipped: Bool) -> BangumiEpisodeSkipAction? {
        let safePosition = max(currentPositionMs, 0)
        if let range = resolveRange(skip?.op, durationMs: durationMs), !openingAlreadySkipped, safePosition >= range.lowerBound, safePosition < range.upperBound {
            return BangumiEpisodeSkipAction(kind: .opening, seekToMs: range.upperBound)
        }
        if let range = resolveRange(skip?.ed, durationMs: durationMs), !endingAlreadySkipped, safePosition >= range.lowerBound, safePosition < range.upperBound {
            return BangumiEpisodeSkipAction(kind: .ending, seekToMs: range.upperBound)
        }
        return nil
    }
}