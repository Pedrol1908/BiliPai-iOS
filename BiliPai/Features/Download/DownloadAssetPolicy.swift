import Foundation

/// 上游 DownloadAssetPolicy.kt 的 Swift 对照：分块范围/完成校验、Content-Range 解析与下载资产状态摘要。
let DEFAULT_PARALLEL_CHUNK_THRESHOLD_BYTES: Int64 = 8 * 1024 * 1024

struct DownloadRangeProbe: Equatable {
    let totalBytes: Int64
    let supportsRanges: Bool
    var strongETag: String? = nil
}

struct DownloadChunkRange: Equatable {
    let index: Int
    let startBytes: Int64
    let endBytesInclusive: Int64
    var sizeBytes: Int64 { endBytesInclusive - startBytes + 1 }
}

struct DownloadAssetSummary: Equatable {
    let videoText: String?
    let audioText: String?
    let danmakuText: String?
    let subtitleText: String?
}

enum DownloadAssetKind: Int, CaseIterable {
    case video, audio, danmaku, subtitle
}

enum DownloadAssetStatus: Equatable {
    case pending, downloading, completed, failed, skipped
}

struct DownloadAssetState: Equatable {
    let kind: DownloadAssetKind
    var status: DownloadAssetStatus = .pending
    var downloadedBytes: Int64 = 0
    var totalBytes: Int64 = 0
}

struct DownloadTask: Equatable {
    var assets: [DownloadAssetState] = []

    func assetState(_ kind: DownloadAssetKind) -> DownloadAssetState? {
        assets.last(where: { $0.kind == kind })
    }

    func withAssetState(_ next: DownloadAssetState) -> DownloadTask {
        var copy = self
        let replaced = assets.filter { $0.kind != next.kind } + [next]
        copy.assets = replaced.sorted { $0.kind.rawValue < $1.kind.rawValue }
        return copy
    }
}

enum DownloadAssetPolicy {
    static func shouldUseParallelChunks(totalBytes: Int64, supportsRanges: Bool, thresholdBytes: Int64 = DEFAULT_PARALLEL_CHUNK_THRESHOLD_BYTES, maxChunks: Int = 4) -> Bool {
        supportsRanges && totalBytes >= thresholdBytes && maxChunks > 1
    }

    static func shouldReuseCompletedAsset(outputBytes: Int64, totalBytes: Int64) -> Bool {
        totalBytes > 0 && outputBytes == totalBytes
    }

    static func shouldDiscardCompletedAsset(outputBytes: Int64, totalBytes: Int64) -> Bool {
        totalBytes > 0 && outputBytes > totalBytes
    }

    static func resolveCompletedChunkBytes(chunkBytes: Int64, expectedBytes: Int64) -> Int64 {
        (chunkBytes >= 1 && chunkBytes <= expectedBytes) ? chunkBytes : 0
    }

    static func isDownloadChunkComplete(chunkBytes: Int64, expectedBytes: Int64) -> Bool {
        chunkBytes == expectedBytes
    }

    static func resolveDownloadChunkRanges(totalBytes: Int64, maxChunks: Int = 4) -> [DownloadChunkRange] {
        if totalBytes <= 0 || maxChunks <= 1 {
            return [DownloadChunkRange(index: 0, startBytes: 0, endBytesInclusive: max(totalBytes - 1, 0))]
        }
        let clampedMax = min(Int64(maxChunks), max(1, min(totalBytes, Int64(Int32.max))))
        let chunkCount = Int(clampedMax)
        let baseSize = totalBytes / Int64(chunkCount)
        let remainder = totalBytes % Int64(chunkCount)
        var start: Int64 = 0
        var ranges: [DownloadChunkRange] = []
        for index in 0..<chunkCount {
            let size = baseSize + (Int64(index) < remainder ? 1 : 0)
            let end = start + size - 1
            ranges.append(DownloadChunkRange(index: index, startBytes: start, endBytesInclusive: end))
            start = end + 1
        }
        return ranges
    }

    static func parseDownloadContentRange(_ contentRange: String?) -> DownloadRangeProbe? {
        let trimmed = (contentRange ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let pattern = "^bytes\\s+(\\d+)-(\\d+)/(\\d+|\\*)$"
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else { return nil }
        let range = NSRange(location: 0, length: (trimmed as NSString).length)
        guard let match = regex.firstMatch(in: trimmed, range: range), let totalRange = Range(match.range(at: 3), in: trimmed) else { return nil }
        let total = Int64(trimmed[totalRange]) ?? 0
        return DownloadRangeProbe(totalBytes: max(total, 0), supportsRanges: true)
    }

    static func resolveDownloadAssetSummary(task: DownloadTask) -> DownloadAssetSummary {
        func textFor(_ kind: DownloadAssetKind, _ label: String) -> String? {
            guard let state = task.assetState(kind) else { return nil }
            switch state.status {
            case .downloading:
                let percent: Int
                if state.totalBytes <= 0 { percent = 0 } else { percent = min(max(Int((Double(max(0, state.downloadedBytes)) / Double(state.totalBytes) * 100).rounded(.towardZero)), 0), 100) }
                return label + " " + String(percent) + "%"
            case .completed: return label + "完成"
            case .failed: return label + "失败"
            case .skipped: return label + "跳过"
            case .pending: return label + "等待"
            }
        }
        return DownloadAssetSummary(videoText: textFor(.video, "视频"), audioText: textFor(.audio, "音频"), danmakuText: textFor(.danmaku, "弹幕"), subtitleText: textFor(.subtitle, "字幕"))
    }
}