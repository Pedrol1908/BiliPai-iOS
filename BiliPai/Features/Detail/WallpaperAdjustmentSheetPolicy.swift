import Foundation

/// 上游 profile/WallpaperAdjustmentSheet.kt 的 Swift 对照：个人页壁纸调整面板（桌面/平板/手机形态 Tab、可调整门控与当前壁纸 URL）。
struct WallpaperAdjustmentSheetSpec: Equatable {
    var wallpaperUrl: String?
    var canAdjust: Bool
    var supportsMultipleDeviceTabs: Bool
    var selectedDeviceTab: String
}

func resolveWallpaperAdjustmentSheetSpec(wallpaperUrl: String?, isTablet: Bool, isLandscape: Bool) -> WallpaperAdjustmentSheetSpec {
    let url = wallpaperUrl?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return WallpaperAdjustmentSheetSpec(wallpaperUrl: url.isEmpty ? nil : url, canAdjust: !url.isEmpty, supportsMultipleDeviceTabs: true, selectedDeviceTab: isTablet ? "TABLET" : "PHONE")
}