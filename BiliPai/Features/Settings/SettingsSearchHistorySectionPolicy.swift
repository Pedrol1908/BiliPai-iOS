import Foundation

/// 上游 settings/screen/SettingsSearchHistorySection.kt 的 Swift 对照：设置搜索历史区（12 个快捷主题、历史去重上限、单条移除与清空、点击回填查询）。
let SETTINGS_SEARCH_QUICK_TOPICS: [String] = [
    "液态玻璃", "环境光", "响度", "倍速锁定", "应用图标", "迷你播放器",
    "后台播放", "SponsorBlock", "清晰度", "弹幕", "底部导航栏", "主题色"
]

func resolveSettingsSearchHistoryAfterSubmit(history: [String], query: String, maxEntries: Int = 12) -> [String] {
    let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.isEmpty { return history }
    let deduped = history.filter { $0 != trimmed }
    return Array(([trimmed] + deduped).prefix(max(maxEntries, 1)))
}

func resolveSettingsSearchHistoryAfterRemoval(history: [String], entry: String) -> [String] {
    history.filter { $0 != entry }
}

func resolveSettingsSearchQuickTopics() -> [String] { SETTINGS_SEARCH_QUICK_TOPICS }