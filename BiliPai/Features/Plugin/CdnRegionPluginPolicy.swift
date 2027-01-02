import Foundation

/// 上游 plugin/CdnRegionPlugin.kt 的 Swift 对照：CDN 区域插件（探测采样 32KiB、最多 64 个签名健康主机、10 分钟活跃会话 TTL、区域目录过滤去空白去重与带过期衰减的健康缓存）。
let CDN_PROBE_SAMPLE_BYTES = 32 * 1024
let MAX_SIGNED_CDN_HEALTH_HOSTS = 64
let CDN_ACTIVE_PLAYBACK_SESSION_TTL_MS: Int64 = 10 * 60_000

struct CdnRegionPluginCacheSpec: Equatable {
    var selectedRegion: String = ""
    var selectedHosts: [String] = []
    var fallbackRegion: String = ""
    var fallbackUsed: Bool = false
    var refreshedAtMs: Int64 = 0
    var lastError: String? = nil
    var customRulesCount: Int = 0
    var strictCustomCdn: Bool = false
    var prefetchEnabled: Bool = false
    var parallelDownloadEnabled: Bool = false
    var accelerationMode: String = ""
    var experimentalRewriteEnabled: Bool = false
    var parallelMirrorMode: String = "AUTO_ADAPTIVE"
    var parallelConcurrency: Int = 0
    var parallelAllowCellular: Bool = false
    var parallelCustomHosts: [String] = []
}

func normalizeCdnRegionCatalogSpec(_ catalog: [String: [String]]) -> [String: [String]] {
    catalog.filter { !$0.value.allSatisfy { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty } }
        .mapValues { entry in
            var seen = Set<String>()
            var hosts: [String] = []
            for host in entry {
                let trimmed = host.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty && seen.insert(trimmed).inserted { hosts.append(trimmed) }
            }
            return hosts
        }
}

func isCdnActivePlaybackSessionExpiredSpec(lastActiveAtMs: Int64, nowMs: Int64) -> Bool {
    nowMs - lastActiveAtMs >= CDN_ACTIVE_PLAYBACK_SESSION_TTL_MS
}

func canRecordSignedCdnHealthHostSpec(recordedHostCount: Int) -> Bool { recordedHostCount < MAX_SIGNED_CDN_HEALTH_HOSTS }