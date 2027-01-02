import Foundation

/// 上游 settings/screen/IconSettingsScreen.kt 的 Swift 对照：应用图标设置（9 个内置图标键、容器色 30% surfaceVariant 混色、主题图标专用资源与明暗 3D/雪未来变体）。
let ICON_SETTINGS_CONTAINER_BLEND_FACTOR: Float = 0.3
let ICON_SETTINGS_DEFAULT_KEYS: [String] = [
    "icon_blue_snow_maid", "icon_blue_snow_maid_announcement", "icon_blue_snow_maid_front", "icon_3d",
    "icon_bilipai", "icon_bilipai_pink", "icon_bilipai_white", "icon_bilipai_theme", "icon_bilipai_monet",
]
let ICON_SETTINGS_THEME_ICON_KEY = "icon_bilipai_theme"

func blendIconSettingsContainerHex(backgroundHex: UInt32, surfaceVariantHex: UInt32) -> String {
    let f = ICON_SETTINGS_CONTAINER_BLEND_FACTOR
    func mix(_ a: UInt32, _ b: UInt32) -> UInt32 { UInt32((Float(a) + (Float(b) - Float(a)) * f).rounded()) }
    let r = mix((backgroundHex >> 16) & 0xFF, (surfaceVariantHex >> 16) & 0xFF)
    let g = mix((backgroundHex >> 8) & 0xFF, (surfaceVariantHex >> 8) & 0xFF)
    let b = mix(backgroundHex & 0xFF, surfaceVariantHex & 0xFF)
    return String(format: "#%02X%02X%02X", min(r, 255), min(g, 255), min(b, 255))
}

func resolveIconOptionPreviewResSpec(iconKey: String, isDarkAppearance: Bool) -> String {
    switch (iconKey, isDarkAppearance) {
    case ("icon_3d", false): return "ic_launcher_3d_light_round"
    case ("icon_3d", true): return "ic_launcher_3d_dark_round"
    case ("icon_blue_snow_maid", false): return "ic_launcher_blue_snow_maid_light_round"
    case ("icon_blue_snow_maid", true): return "ic_launcher_blue_snow_maid_dark_round"
    case ("icon_blue_snow_maid_announcement", false): return "ic_launcher_blue_snow_maid_announcement_light_round"
    case ("icon_blue_snow_maid_announcement", true): return "ic_launcher_blue_snow_maid_announcement_dark_round"
    case ("icon_blue_snow_maid_front", false): return "ic_launcher_blue_snow_maid_front_light_round"
    case ("icon_blue_snow_maid_front", true): return "ic_launcher_blue_snow_maid_front_dark_round"
    case (ICON_SETTINGS_THEME_ICON_KEY, _): return "ic_bilipai_theme_000"
    default: return "ic_launcher_round_\(iconKey.replacingOccurrences(of: "icon_", with: ""))"
    }
}