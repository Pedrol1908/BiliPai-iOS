import Foundation

/// 上游 dynamic/components/DynamicFilterSheet.kt 的 Swift 对照：动态筛选面板（类型选项、选中/应用/重置、导航栏内边距与空选项禁用）。
struct DynamicFilterSheetSpec: Equatable {
    var visible: Bool
    var options: [String]
    var selectedOption: String?
    var canApply: Bool
    var canReset: Bool
    var appliesNavigationBarPadding: Bool = true
}

func resolveDynamicFilterSheetSpec(visible: Bool, options: [String], selectedOption: String?, hasActiveFilter: Bool) -> DynamicFilterSheetSpec {
    let validSelection = selectedOption.flatMap { options.contains($0) ? $0 : nil }
    return DynamicFilterSheetSpec(visible: visible, options: options, selectedOption: validSelection, canApply: validSelection != nil && !options.isEmpty, canReset: hasActiveFilter)
}

func resolveDynamicFilterAppliedSelection(current: String?, tapped: String, options: [String]) -> String? {
    if !options.contains(tapped) { return current }
    return current == tapped ? nil : tapped
}