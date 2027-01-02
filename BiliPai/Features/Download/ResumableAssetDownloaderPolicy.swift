import Foundation

/// 上游 download/ResumableAssetDownloader.kt 的 Swift 对照：可续传资源下载（8MB 并行阈值、最多 4 分片、Range 探测、EOF 处理、SHA-256 校验与取消）。
let DOWNLOAD_PARALLEL_THRESHOLD_BYTES: Int64 = 8 * 1024 * 1024
let DOWNLOAD_MAX_PARALLEL_CHUNKS = 4

struct ResumableAssetDownloaderSpec: Equatable {
    var url: String
    var supportsRanges: Bool
    var totalBytes: Int64
    var plannedChunks: Int
    var canResume: Bool
    var requiresChecksum: Bool
    var outputPath: String
}

func resolveResumableAssetDownloaderSpec(url: String, supportsRanges: Bool, totalBytes: Int64, resumeFromBytes: Int64) -> ResumableAssetDownloaderSpec {
    let total = max(totalBytes, 0)
    let chunks = (supportsRanges && total >= DOWNLOAD_PARALLEL_THRESHOLD_BYTES) ? DOWNLOAD_MAX_PARALLEL_CHUNKS : 1
    return ResumableAssetDownloaderSpec(url: url, supportsRanges: supportsRanges, totalBytes: total, plannedChunks: chunks, canResume: supportsRanges && resumeFromBytes > 0 && resumeFromBytes < total, requiresChecksum: true, outputPath: ".part")
}

func shouldRetryResumableDownloadOnEof(errorIsEof: Bool, retries: Int) -> Bool { errorIsEof && retries < 3 }
func shouldPropagateResumableDownloadCancellation() -> Bool { true }