import Foundation

/// 上游 search/SearchActivity.kt 的 Swift 对照：显式搜索入口（OCR/外部工具）转发 ACTION_SEARCH 查询并结束当前入口。
struct SearchActivityForward: Equatable {
    var isSearchAction: Bool
    var query: String?
    var shouldFinish: Bool = true
}

func resolveSearchActivityForward(action: String?, query: String?) -> SearchActivityForward {
    let isSearch = action?.lowercased() == "android.intent.action.search"
    return SearchActivityForward(isSearchAction: isSearch, query: isSearch ? query : nil)
}

func resolveForwardedSearchQuery(_ query: String?) -> String? {
    guard let query = query else { return nil }
    let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? nil : trimmed
}