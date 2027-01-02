import Foundation

/// 上游 download/DownloadManager.kt 的 Swift 对照：下载管理策略（默认封装器采样缓冲 1MB；PartialContentRange 解析 bytes start-end/total 与 isValidPartialContent 校验 206 与范围匹配/期望总长；按输入广告上限解析封装器采样缓冲；下载专用 Cookie 仅对 https 的 B 站媒体域名保留；播放器下载客户端按代理修订号缓存并在修订变化时重建）。
let DOWNLOAD_MANAGER_POLICY_DEFAULT_MUXER_SAMPLE_BUFFER_SIZE_BYTES = 1024 * 1024

struct DownloadManagerPolicyPartialContent: Equatable {
    let start: Int64
    let end: Int64
    let total: Int64?
}

func parseDownloadManagerPolicyContentRange(_ contentRange: String?) -> DownloadManagerPolicyPartialContent? {
    guard let raw = contentRange?.trimmingCharacters(in: .whitespacesAndNewlines), raw.hasPrefix("bytes ") else { return nil }
    let body = raw.dropFirst(6)
    let parts = body.split(separator: "/", maxSplits: 1)
    guard parts.count == 2 else { return nil }
    let rangeParts = parts[0].split(separator: "-", maxSplits: 1)
    guard rangeParts.count == 2, let start = Int64(rangeParts[0]), let end = Int64(rangeParts[1]), start >= 0, end >= start else { return nil }
    let total: Int64?
    if parts[1] == "*" {
        total = nil
    } else if let parsedTotal = Int64(parts[1]) {
        total = parsedTotal
    } else {
        return nil
    }
    return DownloadManagerPolicyPartialContent(start: start, end: end, total: total)
}

func isValidDownloadManagerPolicyPartialContent(responseCode: Int, contentRange: String?, requestedStart: Int64, requestedEnd: Int64, expectedTotal: Int64? = nil) -> Bool {
    guard responseCode == 206 else { return false }
    guard let parsed = parseDownloadManagerPolicyContentRange(contentRange) else { return false }
    guard parsed.start == requestedStart, parsed.end == requestedEnd else { return false }
    if let expectedTotal = expectedTotal {
        guard parsed.total == expectedTotal else { return false }
    }
    return true
}

func resolveDownloadManagerPolicyMuxerSampleBufferSize(maxInputSizes: [Int], defaultBytes: Int = DOWNLOAD_MANAGER_POLICY_DEFAULT_MUXER_SAMPLE_BUFFER_SIZE_BYTES) -> Int {
    let advertised = maxInputSizes.filter { $0 > 0 }.max() ?? 0
    return max(defaultBytes, advertised)
}

func shouldAttachDownloadManagerPolicyCookie(scheme: String, host: String, mediaHosts: Set<String>) -> Bool {
    scheme.lowercased() == "https" && mediaHosts.contains(host.lowercased())
}

struct DownloadManagerPolicyMediaClientCache: Equatable {
    var revision: Int64?
    var clientIdentifier: String?
}

func resolveDownloadManagerPolicyMediaClientCache(cache: DownloadManagerPolicyMediaClientCache, currentRevision: Int64) -> (needsRebuild: Bool, cache: DownloadManagerPolicyMediaClientCache) {
    if let cachedRevision = cache.revision, cachedRevision == currentRevision, cache.clientIdentifier != nil {
        return (false, cache)
    }
    return (true, DownloadManagerPolicyMediaClientCache(revision: currentRevision, clientIdentifier: "playback-" + String(currentRevision)))
}

func shouldFollowDownloadManagerPolicyRedirects() -> Bool {
    true
}

func resolveDownloadManagerPolicyRangeHeader(start: Int64, end: Int64) -> String {
    "bytes=" + String(start) + "-" + String(end)
}