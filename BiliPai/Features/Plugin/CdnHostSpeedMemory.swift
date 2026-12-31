import Foundation
import CryptoKit

/// 上游 CdnHostSpeedMemory.kt 的 Swift 对照：CDN 节点测速半衰期衰减、匿名网络指纹与持久化快照模型。
let CDN_HOST_SPEED_MEMORY_TTL_MS: Int64 = 12 * 60 * 60 * 1000
let CDN_HOST_SPEED_HALF_LIFE_MS: Int64 = 3 * 60 * 60 * 1000
private let CDN_HOST_SPEED_MAX_BUCKETS = 4
private let CDN_HOST_SPEED_MAX_HOSTS_PER_BUCKET = 16
private let CDN_HOST_SPEED_FLUSH_INTERVAL_MS: Int64 = 60_000
private let CDN_HOST_SPEED_MIN_BYTES_TO_REMEMBER: Int64 = 128 * 1024

struct CdnHostSpeedRecord: Codable, Equatable {
    var ewmaBps: Int64
    var firstByteMs: Int64? = nil
    var updatedAtMs: Int64
}

struct CdnNetworkSpeedBucket: Codable, Equatable {
    var updatedAtMs: Int64 = 0
    var hosts: [String: CdnHostSpeedRecord] = [:]
}

struct CdnHostSpeedMemorySnapshot: Codable, Equatable {
    var buckets: [String: CdnNetworkSpeedBucket] = [:]
}

func resolveDecayedHostSpeedBps(record: CdnHostSpeedRecord, nowMs: Int64, ttlMs: Int64 = CDN_HOST_SPEED_MEMORY_TTL_MS, halfLifeMs: Int64 = CDN_HOST_SPEED_HALF_LIFE_MS) -> Int64 {
    let ageMs = nowMs - record.updatedAtMs
    if ageMs < 0 || ageMs > ttlMs || record.ewmaBps <= 0 { return 0 }
    let periods = min(max(Int(ageMs / max(halfLifeMs, 1)), 0), 16)
    return record.ewmaBps >> Int64(periods)
}

func hashAnonymousNetworkFingerprint(transportTag: String, dnsServers: [String], privateDnsHost: String?) -> String {
    let dns = dnsServers.map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }.filter { !$0.isEmpty }.sorted().joined(separator: ",")
    let privateHost = (privateDnsHost ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    let canonical = transportTag + "|" + dns + "|" + privateHost
    let digest = SHA256.hash(data: Data(canonical.utf8))
    return digest.prefix(8).map { String(format: "%02x", $0) }.joined()
}