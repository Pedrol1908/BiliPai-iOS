import Foundation

/// 上游 video/ui/components/SeekPreviewBubble.kt 的 Swift 对照：进度预览气泡（9:16 竖屏比例、140dp 容器安全边距、120dp 最小高度、<72dp 隐藏、锚点/居中偏移与等比目标矩形）。
let PORTRAIT_SEEK_PREVIEW_ASPECT_RATIO: Float = 9.0 / 16.0
let SEEK_PREVIEW_CONTAINER_MARGIN_DP = 140
let SEEK_PREVIEW_MIN_HEIGHT_CAP_DP = 120
let SEEK_PREVIEW_MIN_VISIBLE_HEIGHT_DP = 72

func resolveSeekPreviewBubbleHeightDp(preferredHeightDp: Int, containerHeightDp: Int) -> Int {
    if containerHeightDp <= 0 { return preferredHeightDp }
    let available = containerHeightDp - SEEK_PREVIEW_CONTAINER_MARGIN_DP
    if available < SEEK_PREVIEW_MIN_VISIBLE_HEIGHT_DP { return 0 }
    return min(preferredHeightDp, available)
}

func resolveSeekPreviewBubbleOffsetPx(placementIsCentered: Bool, offsetX: Float, containerWidth: Float, bubbleWidthPx: Float) -> Int {
    if placementIsCentered { return 0 }
    if containerWidth <= bubbleWidthPx || containerWidth <= 0 { return 0 }
    let halfBubble = bubbleWidthPx / 2
    return Int((min(max(offsetX, halfBubble), containerWidth - halfBubble) - halfBubble).rounded())
}

struct SeekPreviewDestinationRectSpec: Equatable { var offsetX: Int; var offsetY: Int; var width: Int; var height: Int }

func resolveSeekPreviewDestinationRectSpec(sourceWidthPx: Int, sourceHeightPx: Int, containerWidthPx: Int, containerHeightPx: Int) -> SeekPreviewDestinationRectSpec {
    let sw = max(sourceWidthPx, 1), sh = max(sourceHeightPx, 1)
    let cw = max(containerWidthPx, 1), ch = max(containerHeightPx, 1)
    let sourceRatio = Float(sw) / Float(sh)
    let containerRatio = Float(cw) / Float(ch)
    let destWidth: Int, destHeight: Int
    if sourceRatio >= containerRatio {
        destWidth = cw
        destHeight = min(max(Int((Float(cw) / sourceRatio).rounded()), 1), ch)
    } else {
        destHeight = ch
        destWidth = min(max(Int((Float(ch) * sourceRatio).rounded()), 1), cw)
    }
    return SeekPreviewDestinationRectSpec(offsetX: Int((Float(cw - destWidth) / 2).rounded()), offsetY: Int((Float(ch - destHeight) / 2).rounded()), width: destWidth, height: destHeight)
}

func resolveSeekPreviewAnchorPositionMsSpec(hasVideoshotData: Bool, targetPositionMs: Int64, durationMs: Int64) -> Int64 {
    max(targetPositionMs, 0)
}