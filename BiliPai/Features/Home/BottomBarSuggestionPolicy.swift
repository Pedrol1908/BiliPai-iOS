import Foundation

/// 上游 BottomBarSuggestionPolicy.kt 的 Swift 对照：底栏联想数据源决策与配置模型。
enum BottomBarSuggestionSource: Equatable {
    case globalSuggest, followedUp
}

struct BottomBarSuggestionConfig {
    var source: BottomBarSuggestionSource = .globalSuggest
    var loader: (String) async -> [String] = { _ in [] }
    var onSuggestionClick: (String) -> Void = { _ in }
}

enum BottomBarSuggestionPolicy {
    static func resolveBottomBarSuggestionSource(currentNavItem: BottomNavItem, bottomBarSearchSuggestionEnabled: Bool, listScopedSearchActive: Bool) -> BottomBarSuggestionSource {
        if bottomBarSearchSuggestionEnabled && listScopedSearchActive && currentNavItem == .dynamic { return .followedUp }
        return .globalSuggest
    }
}