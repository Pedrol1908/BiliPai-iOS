import Foundation

/// 上游 share/ShareImagePreviewContainer.kt 的 Swift 对照：分享图片预览容器（宿主/图片/视口锚点相对边界、双页进度在矩形间插值、点击收起、裁切到视口）。
struct SharePreviewRect: Equatable {
    var x: Float
    var y: Float
    var width: Float
    var height: Float
}

func resolveSharePreviewRelativeBounds(hostOriginX: Float, hostOriginY: Float, childOriginX: Float, childOriginY: Float, childWidth: Float, childHeight: Float) -> SharePreviewRect {
    SharePreviewRect(x: childOriginX - hostOriginX, y: childOriginY - hostOriginY, width: max(childWidth, 0), height: max(childHeight, 0))
}

func resolveSharePreviewPageRect(imageRect: SharePreviewRect, viewportRect: SharePreviewRect, progress: Float) -> SharePreviewRect {
    let p = min(max(progress, 0), 1)
    let x = viewportRect.x + (imageRect.x - viewportRect.x) * p
    let y = viewportRect.y + (imageRect.y - viewportRect.y) * p
    let w = viewportRect.width + (imageRect.width - viewportRect.width) * p
    let h = viewportRect.height + (imageRect.height - viewportRect.height) * p
    return SharePreviewRect(x: x, y: y, width: w, height: h)
}

func shouldDismissSharePreviewOnTap() -> Bool { true }
func shouldClipSharePreviewToViewport() -> Bool { true }