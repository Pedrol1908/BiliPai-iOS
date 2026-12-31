import Foundation

/// 上游 settings/SettingsSiblingIconPalettePolicy.kt 的 Swift 对照：设置页同级条目七彩入口色板；非彩色主题返回 nil（请求中性色）。
let settingsSiblingIconPalette: [AppRGBA] = [
    AppRGBA(hex: 0xFF6B6B),
    AppRGBA(hex: 0xFF9F43),
    AppRGBA(hex: 0xFFD93D),
    AppRGBA(hex: 0x4CD964),
    AppRGBA(hex: 0x34C3FF),
    AppRGBA(hex: 0x7B61FF),
    AppRGBA(hex: 0xFF6BCB)
]

func resolveSettingsSiblingIconTint(siblingIndex: Int, paletteOffset: Int = 0, colorful: Bool = false) -> AppRGBA? {
    if !colorful { return nil }
    let count = settingsSiblingIconPalette.count
    guard count > 0 else { return nil }
    let index = (((siblingIndex + paletteOffset) % count) + count) % count
    return settingsSiblingIconPalette[index]
}

func resolveSettingsSiblingIconTints(siblingCount: Int, paletteOffset: Int = 0, colorful: Bool = false) -> [AppRGBA?] {
    precondition(siblingCount >= 0, "Sibling count must not be negative")
    return (0..<siblingCount).map { resolveSettingsSiblingIconTint(siblingIndex: $0, paletteOffset: paletteOffset, colorful: colorful) }
}