import Foundation

/// 上游 search/SearchTopBar.kt 的 Swift 对照：搜索顶栏输入框（清除按钮端距 =(高-按钮)/2 至少 2dp、有文本 4dp 尾部间隙、失焦且无选区的省略号覆盖层）。
struct SearchTopBarSpec: Equatable {
    var clearEndPaddingDp: Float
    var textEndGapDp: Float
    var showsEllipsisOverlay: Bool
}

func resolveSearchInputClearEndPaddingDp(inputHeightDp: Int, clearButtonSizeDp: Float) -> Float {
    max((Float(inputHeightDp) - clearButtonSizeDp) / 2, 2)
}

func resolveSearchInputTextEndGapDp(hasText: Bool) -> Float { hasText ? 4 : 0 }

func shouldShowSearchInputEllipsisOverlay(hasText: Bool, isFocused: Bool, hasSelection: Bool, hasComposition: Bool) -> Bool {
    hasText && !isFocused && !hasSelection && !hasComposition
}

func resolveSearchTopBarSpec(inputHeightDp: Int, clearButtonSizeDp: Float, hasText: Bool, isFocused: Bool, hasSelection: Bool, hasComposition: Bool) -> SearchTopBarSpec {
    SearchTopBarSpec(clearEndPaddingDp: resolveSearchInputClearEndPaddingDp(inputHeightDp: inputHeightDp, clearButtonSizeDp: clearButtonSizeDp), textEndGapDp: resolveSearchInputTextEndGapDp(hasText: hasText), showsEllipsisOverlay: shouldShowSearchInputEllipsisOverlay(hasText: hasText, isFocused: isFocused, hasSelection: hasSelection, hasComposition: hasComposition))
}