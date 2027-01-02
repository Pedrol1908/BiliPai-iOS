import Foundation

/// 上游 settings/screen/SettingsSearchScreen.kt 的 Swift 对照：设置搜索页（查询状态、结果/历史/快捷主题显示分支、清空按钮、导航栏内边距与结果点击）。
struct SettingsSearchScreenSpec: Equatable {
    var query: String
    var resultCount: Int
    var historyCount: Int
    var showsHistory: Bool
    var showsQuickTopics: Bool
    var showsEmptyState: Bool
    var canClearQuery: Bool
    var appliesNavigationBarPadding: Bool = true
}

func resolveSettingsSearchScreenSpec(query: String, resultCount: Int, historyCount: Int) -> SettingsSearchScreenSpec {
    let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
    let idle = trimmed.isEmpty
    return SettingsSearchScreenSpec(query: query, resultCount: max(resultCount, 0), historyCount: max(historyCount, 0), showsHistory: idle && historyCount > 0, showsQuickTopics: idle, showsEmptyState: !idle && resultCount == 0, canClearQuery: !trimmed.isEmpty)
}

func shouldShowSettingsSearchResults(queryEmpty: Bool, resultCount: Int) -> Bool { !queryEmpty && resultCount > 0 }