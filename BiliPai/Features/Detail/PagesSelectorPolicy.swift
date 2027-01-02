import Foundation

/// 上游 video/ui/components/PagesSelector.kt 的 Swift 对照：分 P 选择器（分页列表、当前 P 高亮、倒序、自动滚动到当前项、触感与点击切换）。
struct PagesSelectorSpec: Equatable {
    var pages: [String]
    var currentIndex: Int
    var isReversed: Bool
    var orderedLabels: [String]
    var scrollsToCurrent: Bool
    var usesHaptics: Bool
}

func resolvePagesSelectorSpec(pages: [String], currentIndex: Int, isReversed: Bool, usesHaptics: Bool = true) -> PagesSelectorSpec {
    let ordered = isReversed ? Array(pages.reversed()) : pages
    let clamped = min(max(currentIndex, 0), max(pages.count - 1, 0))
    return PagesSelectorSpec(pages: pages, currentIndex: clamped, isReversed: isReversed, orderedLabels: ordered, scrollsToCurrent: pages.count > 0, usesHaptics: usesHaptics)
}

func resolvePagesSelectorLabel(index: Int, title: String) -> String {
    let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? "P\(index + 1)" : trimmed
}