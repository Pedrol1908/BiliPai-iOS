import Foundation

/// 上游 plugin/VideoTagFilter.kt 的 Swift 对照：视频标签关键词归一化/匹配、限流错误判定、缓存 TTL 与失败/限流退避冷却。
let VIDEO_TAG_FILTER_BATCH_TIMEOUT_MS: Int64 = 4_000
let VIDEO_TAG_FILTER_MAX_CONCURRENT_REQUESTS = 2
let VIDEO_TAG_FILTER_REQUEST_INTERVAL_MS: Int64 = 250
let VIDEO_TAG_FILTER_CACHE_TTL_MS: Int64 = 30 * 60 * 1000
let VIDEO_TAG_FILTER_FAILURE_BASE_COOLDOWN_MS: Int64 = 30_000
let VIDEO_TAG_FILTER_FAILURE_MAX_COOLDOWN_MS: Int64 = 10 * 60 * 1000
let VIDEO_TAG_FILTER_RATE_LIMIT_BASE_COOLDOWN_MS: Int64 = 2 * 60 * 1000
let VIDEO_TAG_FILTER_RATE_LIMIT_MAX_COOLDOWN_MS: Int64 = 10 * 60 * 1000
let VIDEO_TAG_FILTER_MAX_PENDING_REQUESTS = 32
let VIDEO_TAG_FILTER_MAX_CACHE_ENTRIES = 512

struct VideoTagLookupError: Error, Equatable {
    let code: Int
    let message: String

    var isRateLimited: Bool {
        code == 403 || code == 412 || code == 429 || code == -412 || code == -429 || (500...599).contains(code)
    }
}

enum VideoTagFilterPolicy {
    static func normalizeKeywords(_ keywords: [String]) -> [String] {
        var seen = Set<String>()
        var result: [String] = []
        for raw in keywords {
            let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty && seen.insert(trimmed).inserted { result.append(trimmed) }
        }
        return result
    }

    static func matchingKeyword(tags: [String], keywords: [String]) -> String? {
        for keyword in normalizeKeywords(keywords) {
            if tags.contains(where: { $0.range(of: keyword, options: .caseInsensitive) != nil }) { return keyword }
        }
        return nil
    }

    /// 已完成标签匹配的条目被屏蔽并返回命中关键词；未完成（tagsFor 返回 nil）的条目保持可见。
    static func filterItems<T>(_ items: [T], keywords: [String], bvid: (T) -> String, tagsFor: (String) -> [String]?) -> (kept: [T], blocked: [(item: T, keyword: String)]) {
        let normalized = normalizeKeywords(keywords)
        if items.isEmpty || normalized.isEmpty { return (items, []) }
        var kept: [T] = []
        var blocked: [(item: T, keyword: String)] = []
        for item in items {
            let id = bvid(item).trimmingCharacters(in: .whitespacesAndNewlines)
            if !id.isEmpty, let tags = tagsFor(id), let keyword = matchingKeyword(tags: tags, keywords: normalized) {
                blocked.append((item, keyword))
            } else {
                kept.append(item)
            }
        }
        return (kept, blocked)
    }

    static func isCacheEntryValid(loadedAtMs: Int64, nowMs: Int64, ttlMs: Int64 = VIDEO_TAG_FILTER_CACHE_TTL_MS) -> Bool {
        nowMs - loadedAtMs < ttlMs
    }

    static func nextFailureCooldownMs(attempts: Int, baseMs: Int64 = VIDEO_TAG_FILTER_FAILURE_BASE_COOLDOWN_MS, maxMs: Int64 = VIDEO_TAG_FILTER_FAILURE_MAX_COOLDOWN_MS) -> Int64 {
        let exponent = min(max(attempts - 1, 0), 20)
        let candidate = Double(baseMs) * pow(2.0, Double(exponent))
        return min(Int64(candidate), maxMs)
    }

    static func nextRateLimitCooldownMs(consecutiveRateLimits: Int, baseMs: Int64 = VIDEO_TAG_FILTER_RATE_LIMIT_BASE_COOLDOWN_MS, maxMs: Int64 = VIDEO_TAG_FILTER_RATE_LIMIT_MAX_COOLDOWN_MS) -> Int64 {
        let exponent = min(max(consecutiveRateLimits - 1, 0), 20)
        let candidate = Double(baseMs) * pow(2.0, Double(exponent))
        return min(Int64(candidate), maxMs)
    }

    static func canStartNewRequest(pendingCount: Int, inFlightCount: Int, nowMs: Int64, nextRequestAtMs: Int64, circuitOpenUntilMs: Int64) -> Bool {
        pendingCount < VIDEO_TAG_FILTER_MAX_PENDING_REQUESTS && inFlightCount < VIDEO_TAG_FILTER_MAX_CONCURRENT_REQUESTS && nowMs >= nextRequestAtMs && nowMs >= circuitOpenUntilMs
    }
}