import Foundation

/// 上游 home/components/VerticalPhoneDock.kt 的 Swift 对照：竖屏侧栏底栏（边距 8dp、紧凑 52dp、播放下方间距 4dp、带文字 64dp 否则 56dp 宽与水平+顶部安全边保护）。
let VERTICAL_PHONE_DOCK_EDGE_PADDING_DP: Float = 8
let VERTICAL_PHONE_DOCK_COMPACT_SIZE_DP: Float = 52
let SIDE_DOCK_PLAYBACK_BOTTOM_SPACING_DP: Float = 4
let VERTICAL_PHONE_DOCK_WIDTH_WITH_LABELS_DP: Float = 64
let VERTICAL_PHONE_DOCK_WIDTH_NO_LABELS_DP: Float = 56

func resolveVerticalPhoneDockWidthSpec(showsTextLabels: Bool) -> Float {
    showsTextLabels ? VERTICAL_PHONE_DOCK_WIDTH_WITH_LABELS_DP : VERTICAL_PHONE_DOCK_WIDTH_NO_LABELS_DP
}

func resolveVerticalPhoneDockSpaceSpec(placement: String, showsTextLabels: Bool) -> (placement: String, widthDp: Float) {
    (placement, resolveVerticalPhoneDockWidthSpec(showsTextLabels: showsTextLabels))
}