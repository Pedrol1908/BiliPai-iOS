import Foundation

/// 上游 plugin/CdnDashSegmentPrefetcher.kt 的 Swift 对照：DASH 分片预取（无状态、调用方持有；目标分片数随缓冲时长；空候选/0 片跳过；可取消，结果记录规划/已缓存/选中主机）。
struct CdnDashPrefetchRequest: Equatable {
    var candidates: [String]
    var trackCacheKey: String
    var bufferedDurationMs: Int64
    var frontierPositionMs: Int64
}

struct CdnDashPrefetchResult: Equatable {
    var plannedSegments: Int
    var cachedSegments: Int
    var selectedHosts: [String]
}

func resolveCdnPrefetchSegmentCount(_ bufferedDurationMs: Int64) -> Int {
    if bufferedDurationMs >= 60000 { return 0 }
    if bufferedDurationMs >= 30000 { return 1 }
    return 2
}

func shouldRunCdnDashPrefetch(_ request: CdnDashPrefetchRequest) -> Bool {
    resolveCdnPrefetchSegmentCount(request.bufferedDurationMs) > 0 && !request.candidates.isEmpty
}

func resolveCdnDashPrefetchResult(request: CdnDashPrefetchRequest, cachedSegments: Int, selectedHosts: [String]) -> CdnDashPrefetchResult {
    let planned = shouldRunCdnDashPrefetch(request) ? resolveCdnPrefetchSegmentCount(request.bufferedDurationMs) : 0
    return CdnDashPrefetchResult(plannedSegments: planned, cachedSegments: min(max(cachedSegments, 0), planned), selectedHosts: selectedHosts)
}