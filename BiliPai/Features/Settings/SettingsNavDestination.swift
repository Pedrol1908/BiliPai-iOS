import Foundation

/// 上游 SettingsNavDestination.kt 的 Swift 对照：设置导航目的地与标题解析。
enum SettingsNavDestination: Equatable {
    case home, search
    case category(SettingsRootCategory)
}

enum SettingsNavDestinationPolicy {
    static func resolveSettingsNavDestinationTitle(_ destination: SettingsNavDestination) -> String {
        switch destination {
        case .home: return "设置"
        case .search: return "搜索"
        case .category(let category): return category.title
        }
    }
}