import Foundation

/// 上游 dynamic/components/DynamicAdaptiveSegmentedControl.kt 的 Swift 对照：动态分段控件（空项不渲染、玻璃指示器适配标签、多选项才支持拖动选择）。
struct DynamicAdaptiveSegmentedControlSpec: Equatable {
    var items: [String]
    var selectedIndex: Int
    var liquidGlassAdaptIndicatorToLabel: Bool
    var liquidGlassEffectsEnabled: Bool = true
    var dragSelectionEnabled: Bool
    var tapPressRefractionEnabled: Bool = true
    var nativeSegmentedControl: Bool = true
}

func resolveDynamicAdaptiveSegmentedControlSpec(items: [String], selectedIndex: Int, liquidGlassEnabled: Bool) -> DynamicAdaptiveSegmentedControlSpec? {
    if items.isEmpty { return nil }
    return DynamicAdaptiveSegmentedControlSpec(items: items, selectedIndex: min(max(selectedIndex, 0), items.count - 1), liquidGlassAdaptIndicatorToLabel: !liquidGlassEnabled, dragSelectionEnabled: items.count > 1)
}

func shouldRenderDynamicAdaptiveSegmentedControl(itemCount: Int) -> Bool { itemCount > 0 }