import Foundation

/// 上游 AppScreenshotRegionPolicy.kt 的 Swift 对照：截图区域归一化、裁剪映射与拖拽调整。
enum AppScreenshotCaptureMode: Int, CaseIterable, Identifiable {
    case fullWindow = 0
    case selectRegion = 1
    var id: Int { rawValue }
    var label: String { self == .fullWindow ? "全屏" : "手选区域" }
    var description: String { self == .fullWindow ? "直接保存当前 BiliPai 窗口" : "先冻结预览，再拖拽选择保存区域" }
    static func fromValue(_ value: Int) -> AppScreenshotCaptureMode { AppScreenshotCaptureMode(rawValue: value) ?? .fullWindow }
}

struct AppScreenshotPoint: Equatable { let x: Float; let y: Float }
struct AppScreenshotSelectionRect: Equatable {
    let left: Float; let top: Float; let right: Float; let bottom: Float
    var width: Float { right - left }
    var height: Float { bottom - top }
}
struct AppScreenshotCropRect: Equatable { let left: Int; let top: Int; let width: Int; let height: Int }
enum RegionDragTarget: Equatable { case new, move, left, right, top, bottom, topLeft, topRight, bottomLeft, bottomRight }

enum AppScreenshotRegionPolicy {
    static let defaultMinSelectionSizePx: Float = 24

    static func normalizeSelectionRect(start: AppScreenshotPoint, end: AppScreenshotPoint, viewportWidth: Float, viewportHeight: Float) -> AppScreenshotSelectionRect {
        func clamp(_ value: Float, _ upper: Float) -> Float { min(max(value, 0), max(upper, 0)) }
        return AppScreenshotSelectionRect(left: clamp(min(start.x, end.x), viewportWidth), top: clamp(min(start.y, end.y), viewportHeight), right: clamp(max(start.x, end.x), viewportWidth), bottom: clamp(max(start.y, end.y), viewportHeight))
    }

    static func isSelectionLargeEnough(rect: AppScreenshotSelectionRect, minimumSizePx: Float = defaultMinSelectionSizePx) -> Bool {
        rect.width >= minimumSizePx && rect.height >= minimumSizePx
    }

    static func mapSelectionRectToBitmap(rect: AppScreenshotSelectionRect, previewWidth: Float, previewHeight: Float, bitmapWidth: Int, bitmapHeight: Int, minimumPreviewSelectionSizePx: Float = defaultMinSelectionSizePx) -> AppScreenshotCropRect? {
        if previewWidth <= 0 || previewHeight <= 0 || bitmapWidth <= 0 || bitmapHeight <= 0 { return nil }
        if !isSelectionLargeEnough(rect: rect, minimumSizePx: minimumPreviewSelectionSizePx) { return nil }
        let scaleX = Float(bitmapWidth) / previewWidth
        let scaleY = Float(bitmapHeight) / previewHeight
        let left = min(max(Int((rect.left * scaleX).rounded()), 0), bitmapWidth - 1)
        let top = min(max(Int((rect.top * scaleY).rounded()), 0), bitmapHeight - 1)
        let right = min(max(Int((rect.right * scaleX).rounded()), left + 1), bitmapWidth)
        let bottom = min(max(Int((rect.bottom * scaleY).rounded()), top + 1), bitmapHeight)
        let width = right - left
        let height = bottom - top
        if width <= 1 || height <= 1 { return nil }
        return AppScreenshotCropRect(left: left, top: top, width: width, height: height)
    }

    static func resolveRegionDragTarget(rect: AppScreenshotSelectionRect?, point: AppScreenshotPoint, hitRadius: Float) -> RegionDragTarget {
        guard let rect else { return .new }
        let x = point.x; let y = point.y
        if x < rect.left - hitRadius || x > rect.right + hitRadius || y < rect.top - hitRadius || y > rect.bottom + hitRadius { return .new }
        let nearLeft = abs(x - rect.left) <= hitRadius
        let nearRight = abs(x - rect.right) <= hitRadius
        let nearTop = abs(y - rect.top) <= hitRadius
        let nearBottom = abs(y - rect.bottom) <= hitRadius
        let left = nearLeft && (!nearRight || abs(x - rect.left) <= abs(x - rect.right))
        let right = nearRight && !left
        let top = nearTop && (!nearBottom || abs(y - rect.top) <= abs(y - rect.bottom))
        let bottom = nearBottom && !top
        if left && top { return .topLeft }
        if right && top { return .topRight }
        if left && bottom { return .bottomLeft }
        if right && bottom { return .bottomRight }
        if left { return .left }
        if right { return .right }
        if top { return .top }
        if bottom { return .bottom }
        if x >= rect.left && x <= rect.right && y >= rect.top && y <= rect.bottom { return .move }
        return .new
    }

    static func adjustRegionSelection(rect: AppScreenshotSelectionRect, target: RegionDragTarget, delta: AppScreenshotPoint, viewportWidth: Float, viewportHeight: Float, minimumSize: Float = defaultMinSelectionSizePx) -> AppScreenshotSelectionRect {
        if viewportWidth <= 0 || viewportHeight <= 0 { return rect }
        let minWidth = min(max(minimumSize, 0), viewportWidth)
        let minHeight = min(max(minimumSize, 0), viewportHeight)
        if target == .move {
            let dx = min(max(delta.x, -rect.left), viewportWidth - rect.right)
            let dy = min(max(delta.y, -rect.top), viewportHeight - rect.bottom)
            return AppScreenshotSelectionRect(left: rect.left + dx, top: rect.top + dy, right: rect.right + dx, bottom: rect.bottom + dy)
        }
        let left = (target == .left || target == .topLeft || target == .bottomLeft) ? min(max(rect.left + delta.x, 0), max(rect.right - minWidth, 0)) : rect.left
        let right = (target == .right || target == .topRight || target == .bottomRight) ? min(max(rect.right + delta.x, min(rect.left + minWidth, viewportWidth)), viewportWidth) : rect.right
        let top = (target == .top || target == .topLeft || target == .topRight) ? min(max(rect.top + delta.y, 0), max(rect.bottom - minHeight, 0)) : rect.top
        let bottom = (target == .bottom || target == .bottomLeft || target == .bottomRight) ? min(max(rect.bottom + delta.y, min(rect.top + minHeight, viewportHeight)), viewportHeight) : rect.bottom
        return AppScreenshotSelectionRect(left: left, top: top, right: right, bottom: bottom)
    }
}