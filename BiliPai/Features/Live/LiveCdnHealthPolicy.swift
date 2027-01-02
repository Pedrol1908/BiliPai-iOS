import Foundation

/// 上游 live/LiveCdnHealthStore.kt 的纯策略部分：直播 CDN 延迟 EWMA、连续故障冷却（45s/120s/300s）与按健康度排序线路。
let LIVE_CDN_MEMORY_TTL_MS: Int64 = 12 * 60 * 60 * 1000
let LIVE_CDN_MAX_BUCKETS = 4
let LIVE_CDN_MAX_HOSTS_PER_BUCKET = 24
let LIVE_CDN_FLUSH_INTERVAL_MS: Int64 = 45_000

struct LiveHostMemoryRecord: Codable, Equatable {
    var ewmaLatencyMs: Int64
    var updatedAtMs: Int64
}

struct LiveNetworkHealthBucket: Codable, Equatable {
    var updatedAtMs: Int64 = 0
    var hosts: [String: LiveHostMemoryRecord] = [:]
}

struct LiveCdnMemorySnapshot: Codable, Equatable {
    var buckets: [String: LiveNetworkHealthBucket] = [:]
}

struct LiveHostHealthEntry: Equatable {
    var ewmaLatencyMs: Int64 = 0
    var failureStreak: Int = 0
    var cooldownUntilMs: Int64 = 0
    var updatedAtMs: Int64 = 0
}

/// 连续故障退避冷却：45s -> 120s -> 300s 封顶，避免坏节点反复拖慢切换。
func computeLiveHostCooldownMs(failureStreak: Int) -> Int64 {
    if failureStreak <= 0 { return 0 }
    if failureStreak == 1 { return 45_000 }
    if failureStreak == 2 { return 120_000 }
    return 300_000
}

func updateLiveEwmaLatencyMs(previousMs: Int64, sampleMs: Int64) -> Int64 {
    let clamped = min(max(sampleMs, 1), 15_000)
    if previousMs <= 0 { return clamped }
    return (previousMs * 65 + clamped * 35) / 100
}

private struct LiveRankedUrl {
    let url: String
    let index: Int
    let cooling: Bool
    let cooldownUntilMs: Int64
    let probeFailed: Bool
    let isPreferred: Bool
    let effectiveLatencyMs: Int64
}

private func normalizeLiveCdnHost(_ raw: String) -> String {
    extractLiveHost(raw).trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
}

/// 结合用户自定义主节点、故障冷却、实时测速与匿名历史首帧延迟对直播 CDN 候选排序。
func rankLiveUrlsByHealth(urls: [String], preferredHost: String?, healthByHost: [String: LiveHostHealthEntry], probeByHost: [String: LiveHostProbeResult] = [:], nowMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000)) -> [String] {
    if urls.count <= 1 { return urls }
    let normalizedPreferred = preferredHost?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    let indexed = urls.enumerated().map { index, url -> LiveRankedUrl in
        let host = normalizeLiveCdnHost(url)
        let health = healthByHost[host]
        let probe = probeByHost[host]
        let cooling = health != nil && (health?.cooldownUntilMs ?? 0) > nowMs
        let probeFailed = probe != nil && probe?.reachable == false
        var rememberedLatency: Int64? = nil
        if let health = health, health.ewmaLatencyMs > 0 {
            let age = nowMs - health.updatedAtMs
            if age >= 0 && age <= LIVE_CDN_MEMORY_TTL_MS { rememberedLatency = health.ewmaLatencyMs }
        }
        let effectiveLatency = (probe?.reachable == true ? probe?.latencyMs : nil) ?? rememberedLatency
        let isPreferred = normalizedPreferred != nil && !normalizedPreferred!.isEmpty && host == normalizedPreferred
        return LiveRankedUrl(url: url, index: index, cooling: cooling, cooldownUntilMs: health?.cooldownUntilMs ?? 0, probeFailed: probeFailed, isPreferred: isPreferred, effectiveLatencyMs: effectiveLatency ?? Int64.max)
    }
    return indexed.sorted { a, b in
        if a.cooling != b.cooling { return !a.cooling }
        if a.probeFailed != b.probeFailed { return !a.probeFailed }
        if a.isPreferred != b.isPreferred { return a.isPreferred }
        if a.effectiveLatencyMs != b.effectiveLatencyMs { return a.effectiveLatencyMs < b.effectiveLatencyMs }
        let ca = a.cooling ? a.cooldownUntilMs : 0, cb = b.cooling ? b.cooldownUntilMs : 0
        if ca != cb { return ca < cb }
        return a.index < b.index
    }.map { $0.url }
}

/// 记录一次探测/首帧结果后的主机健康条目。
func recordLiveHostProbeHealth(previous: LiveHostHealthEntry?, latencyMs: Int64?, nowMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000)) -> LiveHostHealthEntry {
    var entry = previous ?? LiveHostHealthEntry()
    if let latency = latencyMs, latency > 0 {
        entry.ewmaLatencyMs = updateLiveEwmaLatencyMs(previousMs: entry.ewmaLatencyMs, sampleMs: latency)
        entry.failureStreak = 0
        entry.cooldownUntilMs = 0
    } else {
        entry.failureStreak += 1
        entry.cooldownUntilMs = nowMs + computeLiveHostCooldownMs(failureStreak: entry.failureStreak)
    }
    entry.updatedAtMs = nowMs
    return entry
}