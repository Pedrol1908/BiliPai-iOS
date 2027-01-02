import Foundation

/// 上游 dynamic/components/OriginalImageRegion.kt 的 Swift 对照：原图分区解码（按视口区域取瓦片、单瓦片尺寸上限、EXIF 旋转、生命周期恢复才解码、取消透传）。
let ORIGINAL_IMAGE_TILE_MAX_PX = 2048

struct OriginalImageRegionSpec: Equatable {
    var imageWidthPx: Int
    var imageHeightPx: Int
    var tileSizePx: Int
    var exifRotationDegrees: Int
    var decodesOnlyOnResumedLifecycle: Bool = true
    var clipsToBounds: Bool = true
}

func resolveOriginalImageRegionSpec(imageWidthPx: Int, imageHeightPx: Int, exifRotationDegrees: Int) -> OriginalImageRegionSpec {
    let tile = min(max(max(imageWidthPx, imageHeightPx), 1), ORIGINAL_IMAGE_TILE_MAX_PX)
    let normalizedRotation = ((exifRotationDegrees % 360) + 360) % 360
    return OriginalImageRegionSpec(imageWidthPx: max(imageWidthPx, 0), imageHeightPx: max(imageHeightPx, 0), tileSizePx: tile, exifRotationDegrees: normalizedRotation)
}

func shouldDecodeOriginalImageRegionOnLifecycle(lifecycleResumed: Bool) -> Bool { lifecycleResumed }

func resolveOriginalImageVisibleTileRange(offsetX: Float, offsetY: Float, viewportWidth: Float, viewportHeight: Float, scale: Float, tileSizePx: Int) -> (minTile: Int, maxTile: Int) {
    let s = max(scale, 0.0001)
    let left = max(offsetX, 0) / s
    let right = (max(offsetX, 0) + max(viewportWidth, 0)) / s
    let idx = max(tileSizePx, 1)
    return (Int(left) / idx, Int(max(right, 0)) / idx)
}

func shouldPropagateOriginalImageRegionCancellation() -> Bool { true }