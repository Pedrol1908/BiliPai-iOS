import Foundation

/// 上游 dynamic/components/ImagePreviewPageMotion.kt 的 Swift 对照：图片预览翻页缩放（最大 +0.1、随下拉距离线性衰减、视口半高为拖拽范围）。
let IMAGE_PREVIEW_PAGE_ZOOM: Float = 0.1

func resolveImagePreviewPageScale(progress: Float, dragY: Float, viewportHeight: Float) -> Float {
    let dragRange = max(viewportHeight / 2, 1)
    let dragProgress = min(max(abs(dragY) / dragRange, 0), 1)
    return 1 + IMAGE_PREVIEW_PAGE_ZOOM * min(max(progress, 0), 1) * (1 - dragProgress)
}

func shouldUseDrawTransformForPreviewPageMotion() -> Bool { true }
func shouldKeepSourceBoundsInWindowCoordinates() -> Bool { true }