import Foundation

/// 上游 home/components/MaterialSideBar.kt 的 Swift 对照：Material 侧栏（窄栏/永久抽屉按宽度切换、选中项、工具提示、调换位置入口）。
struct MaterialSideBarSpec: Equatable {
    var isRail: Bool
    var isPermanentDrawer: Bool
    var selectedIndex: Int
    var showsTooltips: Bool
    var showsSwapPositionAction: Bool
    var itemCount: Int
}

func resolveMaterialSideBarSpec(windowWidthDp: Float, selectedIndex: Int, itemCount: Int, compactWidthDp: Float = 600) -> MaterialSideBarSpec {
    let rail = windowWidthDp < compactWidthDp
    let index = itemCount > 0 ? min(max(selectedIndex, 0), itemCount - 1) : 0
    return MaterialSideBarSpec(isRail: rail, isPermanentDrawer: !rail, selectedIndex: index, showsTooltips: rail, showsSwapPositionAction: itemCount > 1, itemCount: itemCount)
}

func resolveMaterialSideBarItemIconName(isRail: Bool) -> String { isRail ? "sidebar_rail" : "drawer_item" }