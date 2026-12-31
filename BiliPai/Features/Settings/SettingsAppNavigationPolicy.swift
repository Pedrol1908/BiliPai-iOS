import Foundation

/// 上游 settings/SettingsAppNavigationPolicy.kt 的 Swift 对照：设置子树/搜索路由判定与平板双栏分类解析、详情面板显示门控。
let SETTINGS_SEARCH_ROUTE_BASE = "settings/search"

func isSettingsSubtreeRoute(_ routeBase: String) -> Bool {
    let base = routeBase.trimmingCharacters(in: .whitespacesAndNewlines)
    return base == "settings" || base.hasPrefix("settings/") || base.hasPrefix("settings_")
}

func isSettingsSearchNavRoute(routeBase: String, isSettingsSearchKey: Bool = false) -> Bool {
    isSettingsSearchKey || routeBase == SETTINGS_SEARCH_ROUTE_BASE
}

/// 设置根路由返回 nil；带分类键时取规范化根分类；其余路由按导航键反查根分类。
func resolveSettingsTabletShellCategory(routeBase: String, isSettingsRoot: Bool, category: String?, canonicalCategory: (String) -> String?, rootCategoryForRoute: (String) -> String?) -> String? {
    if isSettingsRoot { return nil }
    if let category = category { return canonicalCategory(category) }
    return rootCategoryForRoute(routeBase)
}

func shouldRenderSettingsTabletDetailPane(selectedCategory: String?, isSearchActive: Bool) -> Bool {
    selectedCategory != nil || isSearchActive
}