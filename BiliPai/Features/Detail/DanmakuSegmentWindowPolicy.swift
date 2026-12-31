import Foundation

/// 上游 DanmakuSegmentWindowPolicy.kt 的 Swift 对照：6 分钟弹幕分段索引与窗口切换/请求/取消策略。
enum DanmakuSegmentWindowPolicy {
    static let segmentDurationMs: Int64 = 360_000

    static func segmentIndexForPosition(_ positionMs: Int64) -> Int {
        Int(max(positionMs, 0) / segmentDurationMs) + 1
    }

    static func segmentWindowForPosition(positionMs: Int64, totalSegments: Int) -> [Int] {
        let safeTotal = max(totalSegments, 1)
        let anchor = min(max(segmentIndexForPosition(positionMs), 1), safeTotal)
        return [anchor - 1, anchor, anchor + 1].filter { $0 >= 1 && $0 <= safeTotal }
    }

    static func shouldReplaceWindow(activeSegments: [Int], positionMs: Int64, totalSegments: Int) -> Bool {
        Set(activeSegments) != Set(segmentWindowForPosition(positionMs: positionMs, totalSegments: totalSegments))
    }

    static func shouldRequestWindow(activeSegments: [Int], pendingSegments: [Int], requestInFlight: Bool, positionMs: Int64, totalSegments: Int, hasMissingSegments: Bool = false, sourceChanged: Bool = false) -> Bool {
        let requested = Set(segmentWindowForPosition(positionMs: positionMs, totalSegments: totalSegments))
        if Set(activeSegments) == requested && !hasMissingSegments && !sourceChanged { return false }
        return !requestInFlight || Set(pendingSegments) != requested
    }

    static func shouldCancelPendingWindow(pendingSegments: [Int], positionMs: Int64, totalSegments: Int) -> Bool {
        !pendingSegments.isEmpty && Set(pendingSegments) != Set(segmentWindowForPosition(positionMs: positionMs, totalSegments: totalSegments))
    }
}