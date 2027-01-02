import Foundation

/// 上游 download/DownloadDanmakuAssetService.kt 的 Swift 对照：下载弹幕资产（本地弹幕清单字段、标准/特殊分片拆分、分片数解析、强制重下与结果路径）。
struct LocalDanmakuManifestSpec: Equatable {
    var bvid: String
    var cid: Int64
    var aid: Int64
    var durationMs: Int64
    var segmentPaths: [String]
    var standardSegmentCount: Int = 0
    var savedAt: Int64
}

func resolveDanmakuAssetSegmentCount(durationMs: Int64) -> Int {
    let segments = Int(max(durationMs, 0) / 360000)
    return min(max(segments, 1), 6)
}

func splitLocalDanmakuSegments(paths: [String], standardCount: Int) -> (standard: [String], special: [String]) {
    let count = max(standardCount, 0)
    let standard = Array(paths.prefix(min(count, paths.count)))
    let special = Array(paths.dropFirst(min(count, paths.count)))
    return (standard, special)
}

struct DownloadDanmakuAssetResultSpec: Equatable {
    var segmentPaths: [String]
    var metadataPath: String?
}

func resolveDownloadDanmakuAssetResult(segmentPaths: [String], metadataPath: String?) -> DownloadDanmakuAssetResultSpec {
    DownloadDanmakuAssetResultSpec(segmentPaths: segmentPaths, metadataPath: metadataPath)
}

func shouldForceDownloadDanmakuAsset(force: Bool, existingSegmentCount: Int) -> Bool { force || existingSegmentCount <= 0 }