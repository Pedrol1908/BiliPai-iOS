import Foundation

/// 上游 settings/screen/SettingsTabletRouteShell.kt 的 Swift 对照：设置平板双栏壳（宽度阈值决定分栏、分类同层替换、搜索/子树路由键判定、根分类选择回调）。
struct SettingsTabletRouteShellSpec: Equatable {
    var usesSplitLayout: Bool
    var showsOpaqueSurfaceHost: Bool
    var categoryNavKey: String
    var isSearchNavKey: Bool
    var isSubtreeNavKey: Bool
}

func resolveSettingsTabletSplitLayoutEnabled(windowWidthDp: Float, foldPosture: String) -> Bool {
    windowWidthDp >= 840 || foldPosture == "FLAT" || foldPosture == "HALF_OPENED"
}

func isSettingsSearchNavKey(_ key: String) -> Bool { key.hasPrefix("settings/search") }
func isSettingsSubtreeNavKey(_ key: String) -> Bool { key.contains("/subtree/") }
func resolveSettingsCategoryNavKey(_ category: SettingsRootCategory) -> String { "settings/category/\(category.rawValue)" }

func resolveSettingsTabletRouteShellSpec(windowWidthDp: Float, foldPosture: String, navKey: String, category: SettingsRootCategory) -> SettingsTabletRouteShellSpec {
    let split = resolveSettingsTabletSplitLayoutEnabled(windowWidthDp: windowWidthDp, foldPosture: foldPosture)
    return SettingsTabletRouteShellSpec(usesSplitLayout: split, showsOpaqueSurfaceHost: split, categoryNavKey: resolveSettingsCategoryNavKey(category), isSearchNavKey: isSettingsSearchNavKey(navKey), isSubtreeNavKey: isSettingsSubtreeNavKey(navKey))
}