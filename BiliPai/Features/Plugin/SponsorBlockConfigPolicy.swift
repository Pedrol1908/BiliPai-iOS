import Foundation

/// 上游 plugin/SponsorBlockConfigStore.kt 的 Swift 对照：播放/Feed 徽标配置读取的启用门控、加载归一化与身份合并决策。
struct SponsorBlockFeedBadgeConfig: Equatable {
    var enabled: Bool
    var dataSourceMode: SponsorBlockDataSourceMode
    var serverBaseUrl: String
}

enum SponsorBlockConfigPolicy {
    /// 插件未启用时播放侧不提供配置；启用但无已存 JSON 时回退默认配置。
    static func resolvePlaybackConfig(enabled: Bool, decoded: SponsorBlockConfig?) -> SponsorBlockConfig? {
        if !enabled { return nil }
        return decoded ?? SponsorBlockConfig()
    }

    /// 读取后的配置：缺省时回退 current 或默认；userId 为空时继承 current.userId。
    static func normalizeLoadedConfig(decoded: SponsorBlockConfig?, current: SponsorBlockConfig?) -> SponsorBlockConfig {
        var loaded = decoded ?? current ?? SponsorBlockConfig()
        if loaded.userId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            loaded.userId = current?.userId ?? ""
        }
        return loaded
    }

    /// 原始配置缺失或未持久化 userId 时需要写回归一化后的配置。
    static func shouldPersistNormalizedConfig(decoded: SponsorBlockConfig?) -> Bool {
        guard let decoded = decoded else { return true }
        return decoded.userId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    static func resolveFeedBadgeConfig(_ config: SponsorBlockConfig, feedBadgeEnabled: Bool) -> SponsorBlockFeedBadgeConfig {
        SponsorBlockFeedBadgeConfig(enabled: feedBadgeEnabled, dataSourceMode: config.dataSourceMode, serverBaseUrl: config.serverBaseUrl)
    }
}