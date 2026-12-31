import Foundation

/// 上游 ListScopedSearchPolicy.kt 的 Swift 对照：底栏列表页内搜索通道解析。
enum ListScopedSearchChannelKind: Equatable { case none, history, favorite, watchLater, dynamic }

enum ListScopedSearchPolicy {
    static func isListScopedSearchActive(bottomBarSearchEnabled: Bool, listScopedSearchEnabled: Bool) -> Bool {
        bottomBarSearchEnabled && listScopedSearchEnabled
    }

    static func resolveListScopedSearchChannelKind(navItemName: String) -> ListScopedSearchChannelKind {
        switch navItemName {
        case "HISTORY": return .history
        case "FAVORITE", "FAVORITE_SUBSCRIBED": return .favorite
        case "WATCHLATER": return .watchLater
        case "DYNAMIC": return .dynamic
        default: return .none
        }
    }
}