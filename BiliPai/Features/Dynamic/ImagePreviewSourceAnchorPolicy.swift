import Foundation

/// 上游 dynamic/components/ImagePreviewSourceAnchor.kt 的 Swift 对照：图片预览落位锚点（窗口矩形、真实圆角、同组图库矩形与稳定身份键）。
struct ImagePreviewRect: Equatable {
    var x: Float = 0, y: Float = 0, width: Float = 0, height: Float = 0
}

struct ImagePreviewSourceAnchor: Equatable {
    var rect: ImagePreviewRect
    var cornerRadiusDp: Float
    var galleryRects: [Int: ImagePreviewRect] = [:]
    var sourceKey: String? = nil
}

/// 惰性计算 boundsInWindow：未附着返回 nil，避免缓存过期坐标。
func resolveImagePreviewSourceRect(explicitRect: ImagePreviewRect?, attachedBounds: ImagePreviewRect?, isAttached: Bool) -> ImagePreviewRect? {
    if let explicit = explicitRect { return explicit }
    guard isAttached else { return nil }
    return attachedBounds
}

/// 显式写入非 nil 矩形时清空坐标引用；写入 nil 只清显式值。
func applyImagePreviewSourceRect(explicitRect: inout ImagePreviewRect?, attachedBounds: inout ImagePreviewRect?, newValue: ImagePreviewRect?) {
    explicitRect = newValue
    if newValue != nil { attachedBounds = nil }
}

func recordImagePreviewGalleryBounds(_ map: inout [Int: ImagePreviewRect], pageIndex: Int, bounds: ImagePreviewRect) {
    map[pageIndex] = bounds
}

/// 预览期间隐藏原位卡片优先按 sourceKey 匹配，几何判定兜底。
func matchImagePreviewSourceAnchor(candidate: ImagePreviewSourceAnchor, targetRect: ImagePreviewRect, sourceKey: String?, tolerancePx: Float = 2) -> Bool {
    if let key = sourceKey, let candidateKey = candidate.sourceKey, !candidateKey.isEmpty, key == candidateKey { return true }
    return abs(candidate.rect.x - targetRect.x) <= tolerancePx && abs(candidate.rect.y - targetRect.y) <= tolerancePx && abs(candidate.rect.width - targetRect.width) <= tolerancePx && abs(candidate.rect.height - targetRect.height) <= tolerancePx
}