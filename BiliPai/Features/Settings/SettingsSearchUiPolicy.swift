import Foundation

/// 上游 settings/screen/SettingsSearchUi.kt 的 Swift 对照：设置搜索行布局（右侧值超过 10 字或含顿号时移到摘要末行，短状态值保留右侧）。
let SETTINGS_SEARCH_TRAILING_VALUE_MAX_CHARS = 10

struct SettingsSearchResultTextLayoutSpec: Equatable {
    var subtitle: String
    var trailingValue: String?
}

func resolveSettingsSearchResultTextLayout(path: String, summarySnippet: String, currentValue: String, formatter: (String) -> String = { "当前：\($0)" }) -> SettingsSearchResultTextLayoutSpec {
    let trimmedValue = currentValue.trimmingCharacters(in: .whitespacesAndNewlines)
    let moveToSubtitle = !trimmedValue.isEmpty && (trimmedValue.count > SETTINGS_SEARCH_TRAILING_VALUE_MAX_CHARS || trimmedValue.contains("、"))
    var lines: [String] = []
    if !path.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { lines.append(path) }
    if !summarySnippet.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { lines.append(summarySnippet) }
    if moveToSubtitle { lines.append(formatter(trimmedValue)) }
    return SettingsSearchResultTextLayoutSpec(subtitle: lines.joined(separator: "\n"), trailingValue: (!trimmedValue.isEmpty && !moveToSubtitle) ? trimmedValue : nil)
}

func shouldShowSettingsSearchEmptyState(query: String, resultCount: Int, isSearching: Bool) -> Bool {
    !isSearching && !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && resultCount == 0
}