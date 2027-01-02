import Foundation

/// 上游 settings/WallpaperPaletteEditor.kt 的 Swift 对照：壁纸取色调色板编辑（按色彩角色覆盖、十六进制文本、按亮度决定前景色、恢复默认与保存）。
struct WallpaperPaletteOverrideSpec: Equatable {
    var role: String
    var colorHex: String
    var isDefault: Bool
    var usesDarkForeground: Bool
}

func formatWallpaperPaletteHex(_ color: UInt32) -> String {
    String(format: "#%08X", color)
}

func resolveWallpaperPaletteForegroundIsDark(luminance: Float) -> Bool { luminance > 0.5 }

func resolveWallpaperPaletteOverrideSpec(role: String, overrides: [String: UInt32], defaults: [String: UInt32]) -> WallpaperPaletteOverrideSpec? {
    guard let fallback = defaults[role] else { return nil }
    let color = overrides[role] ?? fallback
    let luminance = 0.2126 * Float((color >> 16) & 0xFF) / 255 + 0.7152 * Float((color >> 8) & 0xFF) / 255 + 0.0722 * Float(color & 0xFF) / 255
    return WallpaperPaletteOverrideSpec(role: role, colorHex: formatWallpaperPaletteHex(color), isDefault: overrides[role] == nil, usesDarkForeground: resolveWallpaperPaletteForegroundIsDark(luminance: luminance))
}

func resolveWallpaperPaletteResetValue(role: String, defaults: [String: UInt32], current: [String: UInt32]) -> [String: UInt32] {
    var next = current
    next.removeValue(forKey: role)
    return next
}