import Foundation

/// 上游 plugin/AdFilterPlugin.kt 的 Swift 对照：广告过滤插件策略（自定义列表预览上限 3、UP 档案刷新上限 10、事件时间格式 yyyy-MM-dd HH:mm:ss；自定义列表摘要含计数文案「N 个」、预览文案（空列表回落空文案，否则以顿号连接前 N 项）与超出隐藏提示「还有 N 个，展开查看全部」；展开态返回全部否则截取预览上限（下限 1）；移除项按全等过滤；视频标签查询更新流容量 1 丢弃最旧并可主动通知；存在启用的视频标签规则判定需 AdFilterPlugin 或 BiliPaiFeedFilterPlugin 启用且含标签规则；过滤效果提示仅在移除数>0 且插件名非空时发出，冷却取 PLUGIN_EFFECT_HINT_FEED_COOLDOWN_MS；AdFilterConfig 默认：过滤广告推广 true、过滤标题党 true、过滤低质量 false、最低播放量 1000、拉黑 UP 名列表空、拉黑 UP mid 列表空、标题屏蔽词空、标签屏蔽词空；AdFilterPlugin 实现 BuiltinPlugin 与 FeedPlugin<VideoItem>；界面组件含洞察面板、统计块、记录分区与记录卡、记录详情对话框、详情行、芯片、列表项头像、自定义列表区；事件时间按本地时区格式化）。
let AD_FILTER_PLUGIN_SPEC_CUSTOM_LIST_PREVIEW_LIMIT = 3
let AD_FILTER_PLUGIN_SPEC_PROFILE_REFRESH_LIMIT = 10
let AD_FILTER_PLUGIN_SPEC_EVENT_TIME_FORMAT = "yyyy-MM-dd HH:mm:ss"

struct AdFilterPluginSpecCustomListSummary: Equatable {
    let countText: String
    let previewText: String
    let hiddenCountText: String?
}

struct AdFilterPluginSpecConfig: Equatable {
    var filterSponsored: Bool = true
    var filterClickbait: Bool = true
    var filterLowQuality: Bool = false
    var minViewCount: Int = 1000
    var blockedUpNames: [String] = []
    var blockedUpMids: [Int64] = []
    var blockedKeywords: [String] = []
    var blockedTagKeywords: [String] = []
}

func resolveAdFilterPluginSpecCustomListSummary(items: [String], emptyText: String, previewLimit: Int = AD_FILTER_PLUGIN_SPEC_CUSTOM_LIST_PREVIEW_LIMIT) -> AdFilterPluginSpecCustomListSummary {
    let safeLimit = max(1, previewLimit)
    let previewItems = Array(items.prefix(safeLimit))
    let hiddenCount = max(0, items.count - previewItems.count)
    let previewText = items.isEmpty ? emptyText : previewItems.joined(separator: "、")
    let hiddenText = hiddenCount > 0 ? "还有 " + String(hiddenCount) + " 个，展开查看全部" : nil
    return AdFilterPluginSpecCustomListSummary(countText: String(items.count) + " 个", previewText: previewText, hiddenCountText: hiddenText)
}

func resolveAdFilterPluginSpecCustomListVisibleItems(items: [String], expanded: Bool, previewLimit: Int = AD_FILTER_PLUGIN_SPEC_CUSTOM_LIST_PREVIEW_LIMIT) -> [String] {
    expanded ? items : Array(items.prefix(max(1, previewLimit)))
}

func removeAdFilterPluginSpecCustomListItem(items: [String], item: String) -> [String] {
    items.filter { $0 != item }
}

func shouldEmitAdFilterPluginSpecAsyncFeedFilterHint(removedCount: Int, pluginNames: [String]) -> Bool {
    removedCount > 0 && !pluginNames.isEmpty
}

func shouldEnableAdFilterPluginSpecVideoTagRules(adFilterEnabledWithRules: Bool, feedFilterEnabledWithRules: Bool) -> Bool {
    adFilterEnabledWithRules || feedFilterEnabledWithRules
}

func shouldFilterAdFilterPluginSpecSponsored(config: AdFilterPluginSpecConfig) -> Bool {
    config.filterSponsored
}

func shouldFilterAdFilterPluginSpecClickbait(config: AdFilterPluginSpecConfig) -> Bool {
    config.filterClickbait
}

func shouldFilterAdFilterPluginSpecLowView(config: AdFilterPluginSpecConfig, viewCount: Int) -> Bool {
    config.filterLowQuality && viewCount < config.minViewCount
}

func shouldBlockAdFilterPluginSpecUp(config: AdFilterPluginSpecConfig, upName: String, upMid: Int64) -> Bool {
    if upMid > 0 && config.blockedUpMids.contains(upMid) { return true }
    if config.blockedUpNames.contains(where: { $0.lowercased() == upName.lowercased() }) { return true }
    return false
}

func resolveAdFilterPluginSpecMaxProfileRefreshCount(profiles: Int) -> Int {
    min(max(0, profiles), AD_FILTER_PLUGIN_SPEC_PROFILE_REFRESH_LIMIT)
}

func resolveAdFilterPluginSpecEventTime(timestampMs: Int64) -> String {
    let formatter = DateFormatter()
    formatter.dateFormat = AD_FILTER_PLUGIN_SPEC_EVENT_TIME_FORMAT
    formatter.locale = Locale(identifier: "en_US_POSIX")
    return formatter.string(from: Date(timeIntervalSince1970: Double(timestampMs) / 1000.0))
}

func resolveAdFilterPluginSpecVideoTagLookupUpdatesBufferCapacity() -> Int {
    1
}