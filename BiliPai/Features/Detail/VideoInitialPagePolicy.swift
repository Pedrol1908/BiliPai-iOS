import Foundation

/// 上游 VideoInitialPagePolicy.kt 的 Swift 对照：按请求 cid 查找初始分P索引。
enum VideoInitialPagePolicy {
    static func resolveInitialPageIndex(requestedCid: Int64, currentCid: Int64, pageCids: [Int64]) -> Int? {
        guard requestedCid > 0, requestedCid != currentCid else { return nil }
        guard let index = pageCids.firstIndex(of: requestedCid) else { return nil }
        return index
    }
}