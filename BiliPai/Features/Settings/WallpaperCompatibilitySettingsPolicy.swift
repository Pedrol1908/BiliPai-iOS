import Foundation

/// 上游 settings/WallpaperCompatibilitySettings.kt 的 Swift 对照：壁纸取色兼容性设置（从壁纸生成调色板、手动色种、系统壁纸选择、软件解码与取消透传）。
struct WallpaperCompatibilitySettingsSpec: Equatable {
    var autoSeedFromWallpaper: Bool
    var hasManualSeed: Bool
    var manualSeedHex: String?
    var usesSoftwareDecodeForHardwareBitmap: Bool
    var canPickSystemWallpaper: Bool
    var supportsWallpaperColorExtractionSdk: Int = 31
}

func resolveWallpaperCompatibilitySettingsSpec(autoSeed: Bool, manualSeed: UInt32?, sdkInt: Int) -> WallpaperCompatibilitySettingsSpec {
    let seedHex = manualSeed.map { String(format: "#%08X", $0) }
    return WallpaperCompatibilitySettingsSpec(autoSeedFromWallpaper: autoSeed, hasManualSeed: manualSeed != nil, manualSeedHex: seedHex, usesSoftwareDecodeForHardwareBitmap: true, canPickSystemWallpaper: sdkInt >= 24)
}

func shouldRetryWallpaperPaletteWithSoftwareDecode(failedWithHardwareBitmap: Bool) -> Bool { failedWithHardwareBitmap }
func shouldWallpaperCompatibilityPropagateCancellation() -> Bool { true }