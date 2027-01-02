import Foundation

/// 上游 search/SearchStateHosts.kt 的 Swift 对照：搜索页结构状态（输入/联想/正文到达只在结构变化时驱动外壳重组；每个 Pager 页只读自身结果）。
struct SearchScreenStructuralState: Equatable {
    var queryEmpty: Bool
    var suggestionsVisible: Bool
    var hasResultBody: Bool
    var activeType: String
    var loadingFirstPage: Bool
}

func resolveSearchScreenStructuralState(query: String, suggestionsVisible: Bool, hasResultBody: Bool, activeType: String, loadingFirstPage: Bool) -> SearchScreenStructuralState {
    SearchScreenStructuralState(queryEmpty: query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, suggestionsVisible: suggestionsVisible, hasResultBody: hasResultBody, activeType: activeType, loadingFirstPage: loadingFirstPage)
}

struct SearchResultPageState: Equatable {
    var searchType: String
    var items: [String]
    var isLoading: Bool
    var hasError: Bool
}

func resolveSearchResultPageState(activeType: String, itemsByType: [String: [String]], loading: Bool, error: Bool) -> SearchResultPageState {
    SearchResultPageState(searchType: activeType, items: itemsByType[activeType] ?? [], isLoading: loading, hasError: error)
}

func shouldShowSearchSuggestions(query: String, suggestionsVisible: Bool, hasResultBody: Bool) -> Bool {
    suggestionsVisible && !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !hasResultBody
}