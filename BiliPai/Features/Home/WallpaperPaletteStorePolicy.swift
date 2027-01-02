import Foundation

/// 上游 home/components/cards/WallpaperPaletteStore.kt 的 Swift 对照：壁纸取色调色板缓存（按 URI+可见区域+尺寸作键、LRU 命中、亮度带分级、软件解码重试与取消透传）。
struct WallpaperPaletteRequestSpec: Equatable {
    var uri: String
    var visibleRegionX: Float
    var visibleRegionY: Float
    var visibleRegionWidth: Float
    var visibleRegionHeight: Float
    var requestWidth: Int
    var requestHeight: Int
}

struct WallpaperPaletteSwatchSpec: Equatable {
    var colorHex: String
    var luminance: Float
    var luminanceBand: String
    var population: Int
}

func resolveWallpaperPaletteRequestKey(_ request: WallpaperPaletteRequestSpec) -> String {
    String(format: "%@|%.0f,%.0f,%.0f,%.0f|%dx%d", request.uri, request.visibleRegionX, request.visibleRegionY, request.visibleRegionWidth, request.visibleRegionHeight, request.requestWidth, request.requestHeight)
}

func resolveWallpaperLuminanceBand(_ luminance: Float) -> String {
    if luminance < 0.25 { return "DARK" }
    if luminance < 0.6 { return "MID" }
    return "LIGHT"
}

func shouldRetryWallpaperPaletteDecodeWithSoftware(failed: Bool, usedHardwareBitmap: Bool) -> Bool { failed && usedHardwareBitmap }
func shouldPropagateWallpaperPaletteCancellation() -> Bool { true }