import Foundation

/// 上游 settings/diagnostics/PerformanceHistoryChart.kt 的 Swift 对照：性能历史折线图（数据点采样、悬停/键盘选择、无障碍描述与明暗主题对比度阈值）。
struct PerformanceHistoryChartSpec: Equatable {
    var points: [Float]
    var selectedIndex: Int?
    var maxValue: Float
    var minValue: Float
    var accessibilityDescription: String
    var usesKeyboardNavigation: Bool = true
    var adaptiveStrokeForDarkTheme: Bool
}

func resolvePerformanceHistoryChartSpec(points: [Float], selectedIndex: Int?, isDarkTheme: Bool) -> PerformanceHistoryChartSpec {
    let finite = points.filter { $0.isFinite }
    let maxValue = finite.max() ?? 0
    let minValue = finite.min() ?? 0
    let validSelection = selectedIndex.flatMap { points.indices.contains($0) ? $0 : nil }
    let selectedText = validSelection.map { String(format: "，当前选中 %.1f", points[$0]) } ?? ""
    let desc = String(format: "性能历史，共 %d 个采样点，范围 %.1f 到 %.1f%@", points.count, minValue, maxValue, selectedText)
    return PerformanceHistoryChartSpec(points: points, selectedIndex: validSelection, maxValue: maxValue, minValue: minValue, accessibilityDescription: desc, adaptiveStrokeForDarkTheme: isDarkTheme)
}

func resolvePerformanceChartSelectedIndex(current: Int?, keyStep: Int, count: Int) -> Int? {
    guard count > 0 else { return nil }
    let next = (current ?? 0) + keyStep
    return min(max(next, 0), count - 1)
}