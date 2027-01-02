import Foundation

/// 上游 plugin/DanmakuEnhancePlugin.kt 的 Swift 对照：弹幕增强插件策略（插件 id DANMAKU_ENHANCE，名称 w15_dm_plugin_name 弹幕增强，描述 w15_dm_plugin_desc 关键词屏蔽、按用户ID屏蔽、同传弹幕高亮，版本 1.1.1，作者 w15_author_bilipai，图标 ChatBubble，能力清单 apiVersion 1、入口类 com.android.purebilibili.feature.plugin.DanmakuEnhancePlugin、能力 DANMAKU_STREAM/DANMAKU_MUTATION/PLUGIN_STORAGE；配置默认 启用屏蔽 true、启用高亮 true、屏蔽关键词 剧透,前方高能、屏蔽用户ID 空、高亮关键词 【,】,同传,翻译；关键词按逗号切分去空白去重；加载配置时迁移旧弹幕关键词到统一内容过滤规则并在旧字段非空时清空写回；持久化时同步缓存、写配置、按 插件已启用且开启屏蔽 更新统一弹幕过滤开关并通知弹幕插件更新；启用时清计数、加载配置并设置过滤开关；禁用时关闭过滤并清计数；用户屏蔽判定：用户ID空白或缓存为空返回否，归一化为去空白小写，屏蔽项去空白小写后非空且满足相等/前缀/包含任一即命中；过滤入口：未启用屏蔽直接放行，命中用户则计数加一、发出过滤提示并丢弃；高亮样式入口：未启用高亮返回空，命中任一高亮关键词（忽略大小写）返回金色 0xFFFFD700 文本、0x80000000 背景、加粗、缩放 1.05；过滤提示冷却取 PLUGIN_EFFECT_HINT_DANMAKU_COOLDOWN_MS；设置界面含启用屏蔽/启用高亮开关、用户ID列表与高亮关键词编辑弹窗（保存/取消）及关键词计数）。
let DANMAKU_ENHANCE_PLUGIN_SPEC_ID = "DANMAKU_ENHANCE"
let DANMAKU_ENHANCE_PLUGIN_SPEC_VERSION = "1.1.1"
let DANMAKU_ENHANCE_PLUGIN_SPEC_API_VERSION = 1
let DANMAKU_ENHANCE_PLUGIN_SPEC_ENTRY_CLASS = "com.android.purebilibili.feature.plugin.DanmakuEnhancePlugin"
let DANMAKU_ENHANCE_PLUGIN_SPEC_HIGHLIGHT_TEXT_COLOR: UInt32 = 0xFFFFD700
let DANMAKU_ENHANCE_PLUGIN_SPEC_HIGHLIGHT_BACKGROUND_COLOR: UInt32 = 0x80000000
let DANMAKU_ENHANCE_PLUGIN_SPEC_HIGHLIGHT_SCALE: Float = 1.05

struct DanmakuEnhancePluginSpecConfig: Equatable {
    var enableFilter: Bool = true
    var enableHighlight: Bool = true
    var blockedKeywords: String = "剧透,前方高能"
    var blockedUserIds: String = ""
    var highlightKeywords: String = "【,】,同传,翻译"
}

struct DanmakuEnhancePluginSpecStyle: Equatable {
    let textColor: UInt32
    let backgroundColor: UInt32
    let bold: Bool
    let scale: Float
}

func splitDanmakuEnhancePluginSpecKeywords(_ value: String) -> [String] {
    var seen = Set<String>()
    var result: [String] = []
    for part in value.split(separator: ",") {
        let trimmed = part.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty && seen.insert(trimmed).inserted { result.append(trimmed) }
    }
    return result
}

func isDanmakuEnhancePluginSpecUserBlocked(userId: String, blockedUsersCache: [String]) -> Bool {
    if userId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || blockedUsersCache.isEmpty { return false }
    let normalized = userId.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    return blockedUsersCache.contains { blocked in
        let target = blocked.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return !target.isEmpty && (normalized == target || normalized.hasPrefix(target) || normalized.contains(target))
    }
}

func shouldFilterDanmakuEnhancePluginSpecDanmaku(config: DanmakuEnhancePluginSpecConfig, userId: String, blockedUsersCache: [String]) -> Bool {
    guard config.enableFilter else { return false }
    return isDanmakuEnhancePluginSpecUserBlocked(userId: userId, blockedUsersCache: blockedUsersCache)
}

func resolveDanmakuEnhancePluginSpecStyle(config: DanmakuEnhancePluginSpecConfig, content: String, highlightKeywordsCache: [String]) -> DanmakuEnhancePluginSpecStyle? {
    guard config.enableHighlight else { return nil }
    let matched = highlightKeywordsCache.contains { !$0.isEmpty && content.lowercased().contains($0.lowercased()) }
    guard matched else { return nil }
    return DanmakuEnhancePluginSpecStyle(textColor: DANMAKU_ENHANCE_PLUGIN_SPEC_HIGHLIGHT_TEXT_COLOR, backgroundColor: DANMAKU_ENHANCE_PLUGIN_SPEC_HIGHLIGHT_BACKGROUND_COLOR, bold: true, scale: DANMAKU_ENHANCE_PLUGIN_SPEC_HIGHLIGHT_SCALE)
}

func shouldMigrateDanmakuEnhancePluginSpecBlockedKeywords(config: DanmakuEnhancePluginSpecConfig) -> Bool {
    !config.blockedKeywords.isEmpty
}

func resolveDanmakuEnhancePluginSpecConfigAfterMigration(_ config: DanmakuEnhancePluginSpecConfig) -> DanmakuEnhancePluginSpecConfig {
    var next = config
    next.blockedKeywords = ""
    return next
}

func shouldEnableUnifiedDanmakuFiltering(pluginEnabled: Bool, config: DanmakuEnhancePluginSpecConfig) -> Bool {
    pluginEnabled && config.enableFilter
}

func resolveDanmakuEnhancePluginSpecBlockedUserCount(blockedUserIds: String) -> Int {
    splitDanmakuEnhancePluginSpecKeywords(blockedUserIds).count
}

func resolveDanmakuEnhancePluginSpecCapabilities() -> [String] {
    ["DANMAKU_STREAM", "DANMAKU_MUTATION", "PLUGIN_STORAGE"]
}

func resolveDanmakuEnhancePluginSpecNameKey() -> (key: String, fallback: String) {
    ("w15_dm_plugin_name", "弹幕增强")
}

func resolveDanmakuEnhancePluginSpecDescriptionKey() -> (key: String, fallback: String) {
    ("w15_dm_plugin_desc", "关键词屏蔽、按用户ID屏蔽、同传弹幕高亮")
}

func resolveDanmakuEnhancePluginSpecAuthorKey() -> (key: String, fallback: String) {
    ("w15_author_bilipai", "BiliPai项目组")
}

func shouldPersistDanmakuEnhancePluginSpecConfigOnSave() -> Bool {
    true
}