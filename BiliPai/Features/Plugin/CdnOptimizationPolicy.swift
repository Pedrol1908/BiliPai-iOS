import Foundation

/// 上游 plugin/CdnOptimizationPolicy.kt 的 Swift 对照：CDN 字节范围/候选排序/风险判定/缓存键与 DASH MPD BaseURL 重绑。
let CDN_PREFETCH_SAFE_BUFFER_MS: Int64 = 15_000
let CDN_PREFETCH_PROBE_BYTES: Int64 = 32 * 1024

enum CdnOptimizationProfile: String, Equatable {
    case safeSigned = "SAFE_SIGNED"
    case legacyExperimental = "LEGACY_EXPERIMENTAL"
}

struct CdnByteRangeSpan: Equatable {
    var start: Int64
    var endInclusive: Int64
    var length: Int64 { max(endInclusive - start + 1, 0) }
}

struct CdnDashSegment: Equatable {
    var range: CdnByteRangeSpan
    var startTimeUs: Int64
    var durationUs: Int64
}

struct CdnDashIndex: Equatable {
    var segments: [CdnDashSegment]
    var timescale: Int64
}

struct CdnAuthorizedCandidate: Equatable {
    var url: String
    var host: String
    var risky: Bool

    init(url: String) {
        self.url = url
        self.host = hostFromCdnUrl(url)
        self.risky = isRiskyCdnUrl(url)
    }
}

struct CdnOptimizationCandidateHealth: Equatable {
    var latencyMs: Int64 = 0
    var successRate: Double = 1
    var cooldownUntilMs: Int64 = 0
}

struct CdnPlaybackCandidateInput: Equatable {
    var videoUrl: String
    var audioUrl: String? = nil
    var isOriginalSource: Bool = false
}

func hostFromCdnUrl(_ url: String) -> String {
    guard let components = URLComponents(string: url), let host = components.host?.lowercased() else {
        if let schemeRange = url.range(of: "://") {
            let rest = url[schemeRange.upperBound...]
            let end = rest.firstIndex(where: { $0 == "/" || $0 == "?" || $0 == "#" }) ?? rest.endIndex
            return String(rest[..<end]).lowercased()
        }
        return ""
    }
    return host
}

/// 风险域名判定：非 B 站官方 UPOS/Akamai 的第三方代理/未知镜像视为风险。
func isRiskyCdnUrl(_ url: String) -> Bool {
    let host = hostFromCdnUrl(url)
    if host.isEmpty { return true }
    let trustedSuffixes = ["bilivideo.com", "bilivideo.cn", "akamaized.net", "hdslb.com", "bilibili.com", "akamai.net"]
    return !trustedSuffixes.contains { host == $0 || host.hasSuffix("." + $0) }
}

func parseCdnByteRangeSpec(_ raw: String?) -> CdnByteRangeSpan? {
    guard let raw = raw?.trimmingCharacters(in: .whitespacesAndNewlines) else { return nil }
    let parts = raw.split(separator: "-", maxSplits: 1, omittingEmptySubsequences: false)
    guard parts.count == 2, let start = Int64(parts[0]), let end = Int64(parts[1]) else { return nil }
    let range = CdnByteRangeSpan(start: start, endInclusive: end)
    return range.length > 0 ? range : nil
}

func buildAuthorizedCdnCandidates(_ urls: [String]) -> [CdnAuthorizedCandidate] {
    var seen = Set<String>()
    var result: [CdnAuthorizedCandidate] = []
    for url in urls {
        let trimmed = url.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty || !seen.insert(trimmed).inserted { continue }
        result.append(CdnAuthorizedCandidate(url: trimmed))
    }
    return result
}

func scoreCdnCandidate(_ health: CdnOptimizationCandidateHealth?, nowMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000)) -> Double {
    guard let health = health else { return 0.5 }
    if health.cooldownUntilMs > nowMs { return 0 }
    let latencyScore = health.latencyMs > 0 ? max(0, 1 - Double(health.latencyMs) / 5000) : 0.6
    return latencyScore * 0.6 + min(max(health.successRate, 0), 1) * 0.4
}

func sortAuthorizedCdnCandidates(_ candidates: [CdnAuthorizedCandidate], healthByHost: [String: CdnOptimizationCandidateHealth], pinnedHost: String? = nil) -> [CdnAuthorizedCandidate] {
    let normalizedPin = pinnedHost?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() ?? ""
    return candidates.sorted { a, b in
        let pinA = !normalizedPin.isEmpty && a.host == normalizedPin
        let pinB = !normalizedPin.isEmpty && b.host == normalizedPin
        if pinA != pinB { return pinA }
        if a.risky != b.risky { return !a.risky }
        return scoreCdnCandidate(healthByHost[a.host]) > scoreCdnCandidate(healthByHost[b.host])
    }
}

func isRiskyPlaybackCdnCandidate(_ candidate: CdnPlaybackCandidateInput) -> Bool {
    if isRiskyCdnUrl(candidate.videoUrl) { return true }
    if let audio = candidate.audioUrl, isRiskyCdnUrl(audio) { return true }
    return false
}

func sortSafeSignedPlaybackCandidates(_ candidates: [CdnPlaybackCandidateInput], healthByHost: [String: CdnOptimizationCandidateHealth], measuredHost: String? = nil) -> [CdnPlaybackCandidateInput] {
    let measured = measuredHost?.lowercased() ?? ""
    return candidates.sorted { a, b in
        let riskA = isRiskyPlaybackCdnCandidate(a), riskB = isRiskyPlaybackCdnCandidate(b)
        if riskA != riskB { return !riskA }
        let scoreA = scoreCdnCandidate(healthByHost[hostFromCdnUrl(a.videoUrl)])
        let scoreB = scoreCdnCandidate(healthByHost[hostFromCdnUrl(b.videoUrl)])
        if scoreA != scoreB { return scoreA > scoreB }
        let measuredA = a.isOriginalSource && !riskA && hostFromCdnUrl(a.videoUrl) == measured
        let measuredB = b.isOriginalSource && !riskB && hostFromCdnUrl(b.videoUrl) == measured
        return measuredA && !measuredB
    }
}

private func buildCdnTrackCacheKeySpec(trackId: String, url: String) -> String {
    // 稳定哈希：FNV-1a 64 位，避免依赖随机哈希。
    var hash: UInt64 = 1469598103934665603
    for byte in (trackId + "|" + url).utf8 { hash ^= UInt64(byte); hash = hash &* 1099511628211 }
    return "\(trackId)_\(String(hash, radix: 16))"
}

func buildPlaybackCdnCacheKeys(candidates: [CdnPlaybackCandidateInput]) -> [String: String] {
    var result: [String: String] = [:]
    for candidate in candidates {
        if !candidate.videoUrl.isEmpty { result[candidate.videoUrl] = buildCdnTrackCacheKeySpec(trackId: "video", url: candidate.videoUrl) }
        if let audio = candidate.audioUrl, !audio.isEmpty { result[audio] = buildCdnTrackCacheKeySpec(trackId: "audio", url: audio) }
    }
    return result
}

private func escapeCdnXml(_ value: String) -> String {
    value.replacingOccurrences(of: "&", with: "&amp;").replacingOccurrences(of: "\"", with: "&quot;").replacingOccurrences(of: "<", with: "&lt;").replacingOccurrences(of: ">", with: "&gt;")
}

private func replaceCdnBaseUrlTag(mpd: String, oldUrl: String, newUrl: String) -> String {
    guard !oldUrl.isEmpty else { return mpd }
    let pattern = "(<BaseURL(?:\\s+[^>]*)?>)" + NSRegularExpression.escapedPattern(for: escapeCdnXml(oldUrl)) + "(</BaseURL>)"
    guard let regex = try? NSRegularExpression(pattern: pattern) else { return mpd }
    let range = NSRange(mpd.startIndex..<mpd.endIndex, in: mpd)
    let escapedNew = escapeCdnXml(newUrl)
    return regex.stringByReplacingMatches(in: mpd, options: [], range: range, withTemplate: "$1" + escapedNew.replacingOccurrences(of: "$", with: "\\$") + "$2")
}

/// 替换 MPD 中视频/音频 BaseURL 并重排主备优先级；空白选中 URL 返回 nil 表示不由该策略接管。
func rebindCdnMpdBaseUrls(mpd: String, originalVideoUrl: String, originalAudioUrl: String?, selectedVideoUrl: String, selectedAudioUrl: String?) -> String? {
    if selectedVideoUrl.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return nil }
    var result = mpd
    if selectedVideoUrl != originalVideoUrl { result = replaceCdnBaseUrlTag(mpd: result, oldUrl: originalVideoUrl, newUrl: selectedVideoUrl) }
    if let originalAudio = originalAudioUrl, let selectedAudio = selectedAudioUrl, selectedAudio != originalAudio {
        result = replaceCdnBaseUrlTag(mpd: result, oldUrl: originalAudio, newUrl: selectedAudio)
    }
    return result
}