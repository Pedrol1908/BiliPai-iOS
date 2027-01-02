import Foundation

/// 上游 settings/AppSegmentedControl.kt 的 Swift 对照：设置分段控件（空选项不渲染；默认高度/指示器高度沿用底栏液态玻璃规格；拖动选择默认关闭；选中索引解析）。
struct AppSegmentedControlSpec: Equatable {
    var optionCount: Int
    var selectedIndex: Int
    var enabled: Bool
    var dragSelectionEnabled: Bool
    var tapPressRefractionEnabled: Bool = true
    var usesLiquidGlassHost: Bool = true
}

func resolveAppSegmentedControlSpec(values: [String], selectedValue: String, enabled: Bool = true, dragSelectionEnabled: Bool = false) -> AppSegmentedControlSpec? {
    if values.isEmpty { return nil }
    let index = values.firstIndex(of: selectedValue) ?? 0
    return AppSegmentedControlSpec(optionCount: values.count, selectedIndex: index, enabled: enabled, dragSelectionEnabled: dragSelectionEnabled)
}

func resolveAppSegmentedSelectionIndex(values: [String], selectedValue: String) -> Int {
    values.firstIndex(of: selectedValue) ?? 0
}