import Foundation

/// 上游 plugin/bpx/BpxSourceSheets.kt 的 Swift 对照：BPX 频道/搜索源入口（仅启用且未暂停、format=js、bpxVersion=2 的 channel.feed 挂载，按 priority 降序）。
struct BpxChannelFeedMountSpec: Equatable {
    var extensionId: String
    var extensionName: String
    var slot: String
    var priority: Int
    var enabled: Bool
    var format: String
    var bpxVersion: Int
}

func resolveEnabledBpxChannelFeeds(extensions: [BpxChannelFeedMountSpec], paused: Bool) -> [BpxChannelFeedMountSpec] {
    if paused { return [] }
    return extensions
        .filter { $0.enabled && $0.format == "js" && $0.bpxVersion == 2 && $0.slot == "channel.feed" }
        .sorted { $0.priority > $1.priority }
}

func shouldShowBpxChannelFeedsEntryBar(channelFeedCount: Int) -> Bool { channelFeedCount > 0 }

func resolveBpxSearchSourceSheetVisible(extensionCount: Int, paused: Bool) -> Bool { extensionCount > 0 && !paused }