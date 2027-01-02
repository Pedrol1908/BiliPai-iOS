import Foundation

/// 上游 home/components/BottomBarFloatingSegmentedControl.kt 的 Swift 对照：底栏悬浮分段控件（选中索引钳制、指示器中心比例 (n+0.5)/count 与最小两项门槛）。
struct BottomBarFloatingSegmentedControlSpec: Equatable {
    var itemCount: Int
    var selectedIndex: Int
    var indicatorCenterFraction: Float
    var enabled: Bool
    var showsIndicator: Bool
}

func resolveBottomBarFloatingSegmentedControlSpec(itemCount: Int, selectedIndex: Int, enabled: Bool) -> BottomBarFloatingSegmentedControlSpec {
    let count = max(itemCount, 1)
    let index = min(max(selectedIndex, 0), count - 1)
    return BottomBarFloatingSegmentedControlSpec(itemCount: itemCount, selectedIndex: index, indicatorCenterFraction: (Float(index) + 0.5) / Float(count), enabled: enabled, showsIndicator: itemCount > 1)
}