import Foundation

/// 上游 plugin/CdnRangeRequest.kt 的 Swift 对照：CDN Range 样本模型、范围合法性/响应校验、超时解析与失败恢复决策。
let CDN_WINDOW_BYTES: Int64 = 512 * 1024
let CDN_FALLBACK_PROBE_TIMEOUT_MIN_MS: Int64 = 800
let CDN_FALLBACK_PROBE_TIMEOUT_MAX_MS: Int64 = 4_000

struct CdnRangeSample: Equatable {
    var bytes: Data
    var firstByteMs: Int64
    var elapsedMs: Int64
}

func validateCdnRange(_ range: CdnByteRangeSpan) -> Bool {
    range.start >= 0 && range.endInclusive >= range.start && range.length >= 1 && range.length <= CDN_WINDOW_BYTES
}

/// 校验 206 Partial Content 且 Content-Range 与请求区间一致；禁止压缩编码。
func isExactCdnRange(statusCode: Int, contentRangeHeader: String?, range: CdnByteRangeSpan, contentEncoding: String? = nil) -> Bool {
    if statusCode != 206 { return false }
    if let encoding = contentEncoding, !encoding.isEmpty, encoding.lowercased() != "identity" { return false }
    guard let header = contentRangeHeader?.trimmingCharacters(in: .whitespacesAndNewlines) else { return false }
    guard header.lowercased().hasPrefix("bytes ") else { return false }
    let spec = String(header.dropFirst(6))
    let rangePart = spec.split(separator: "/", maxSplits: 1).first.map(String.init) ?? spec
    let bounds = rangePart.split(separator: "-", maxSplits: 1).map(String.init)
    guard bounds.count == 2, let start = Int64(bounds[0]), let end = Int64(bounds[1]) else { return false }
    return start == range.start && end == range.endInclusive
}

func resolveFallbackProbeTimeoutMs(medianFirstByteMs: Int64, minMs: Int64 = CDN_FALLBACK_PROBE_TIMEOUT_MIN_MS, maxMs: Int64 = CDN_FALLBACK_PROBE_TIMEOUT_MAX_MS) -> Int64 {
    guard medianFirstByteMs > 0 else { return maxMs }
    let candidate = medianFirstByteMs * 2
    return min(max(candidate, minMs), maxMs)
}

func resolveCdnRangeFallbackHost(_ host: String?) -> String {
    guard let host = host?.trimmingCharacters(in: .whitespacesAndNewlines), !host.isEmpty else { return "" }
    return host.lowercased()
}

/// Range 探测候选排序：优先已验证可达且延迟更低者；失败候选不参与。
func selectFirstVerifiedCdnCandidate(_ candidates: [(host: String, reachable: Bool, latencyMs: Int64?)]) -> String? {
    candidates.filter { $0.reachable }.min { ($0.latencyMs ?? Int64.max) < ($1.latencyMs ?? Int64.max) }?.host
}