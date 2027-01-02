import Foundation

/// 上游 settings/LineIconColorPreference.kt 的 Swift 对照：线性图标颜色偏好（跟随主题或自定义颜色、十六进制显示、预览色块、恢复默认与 IME 适配）。
struct LineIconColorPreferenceSpec: Equatable {
    var followTheme: Bool
    var customColorHex: String?
    var previewColorHex: String
    var canReset: Bool
    var appliesImePadding: Bool = true
}

func formatLineIconColorHex(_ argb: UInt32) -> String {
    String(format: "#%08X", argb)
}

func resolveLineIconColorPreferenceSpec(followTheme: Bool, customColorArgb: UInt32?, themeDefaultColorArgb: UInt32) -> LineIconColorPreferenceSpec {
    let effective = followTheme ? themeDefaultColorArgb : (customColorArgb ?? themeDefaultColorArgb)
    return LineIconColorPreferenceSpec(followTheme: followTheme, customColorHex: followTheme ? nil : customColorArgb.map { formatLineIconColorHex($0) }, previewColorHex: formatLineIconColorHex(effective), canReset: !followTheme && customColorArgb != nil)
}

func shouldApplyLineIconColorImmediatelyOnPick() -> Bool { true }