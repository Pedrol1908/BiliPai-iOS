import Foundation

/// 上游 home/components/LiquidGlassSideBar.kt 的 Swift 对照：液态玻璃侧栏（轨道/指示器/项槽/操作按钮四段结构、选中索引钳制与横纵向布局判定）。
struct LiquidGlassSideBarSpec: Equatable {
    var itemCount: Int
    var selectedIndex: Int
    var vertical: Bool
    var showsActionButton: Bool
    var indicatorFraction: Float
}

func resolveLiquidGlassSideBarSpec(itemCount: Int, selectedIndex: Int, containerWidthDp: Float, containerHeightDp: Float, showsActionButton: Bool) -> LiquidGlassSideBarSpec {
    let count = max(itemCount, 1)
    let index = min(max(selectedIndex, 0), count - 1)
    return LiquidGlassSideBarSpec(itemCount: itemCount, selectedIndex: index, vertical: containerHeightDp >= containerWidthDp, showsActionButton: showsActionButton, indicatorFraction: (Float(index) + 0.5) / Float(count))
}