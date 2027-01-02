import Foundation

/// 上游 settings/screen/SettingsTabletShell.kt 的 Swift 对照：平板设置双栏外壳（有选中分类才显示详情、搜索激活时隐藏空详情、10dp 详情内边距与分类图标着色）。
struct SettingsTabletShellSpec: Equatable {
    var showsDetailPane: Bool
    var showsEmptyDetail: Bool
    var isSearchActive: Bool
    var isNestedInCategory: Bool
    var detailPanePaddingDp: Int
    var categoryCount: Int
}

func shouldShowSettingsTabletDetailPane(hasSelectedCategory: Bool, isSearchActive: Bool) -> Bool {
    hasSelectedCategory || isSearchActive
}

func resolveSettingsTabletShellSpec(hasSelectedCategory: Bool, isSearchActive: Bool, isNestedInCategory: Bool, categoryCount: Int, wideLayout: Bool) -> SettingsTabletShellSpec {
    let showsDetail = shouldShowSettingsTabletDetailPane(hasSelectedCategory: hasSelectedCategory, isSearchActive: isSearchActive)
    return SettingsTabletShellSpec(showsDetailPane: showsDetail, showsEmptyDetail: wideLayout && !hasSelectedCategory && !isSearchActive, isSearchActive: isSearchActive, isNestedInCategory: isNestedInCategory, detailPanePaddingDp: wideLayout ? 20 : 0, categoryCount: max(categoryCount, 0))
}