import Foundation

/// 上游 settings/ThemeCustomColorPickerDialog.kt 的 Swift 对照：主题自定义取色（HSV 色相 0..360 与饱和/亮度 0..1、#RRGGBB HEX 校验、1/3/4 位简写拒绝与常用色展开开关）。
struct ThemeColorSelectionSpec: Equatable {
    var hueDegrees: Float
    var saturation: Float
    var brightness: Float
    var pendingHex: String
    var isHexValid: Bool
    var saturationPercent: Int
    var brightnessPercent: Int
    var hueDegreesRounded: Int
}

func isValidThemeCustomColorHex(_ raw: String) -> Bool {
    var hex = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    if hex.hasPrefix("#") { hex.removeFirst() }
    guard hex.count == 6 else { return false }
    return hex.allSatisfy { $0.isHexDigit }
}

func normalizedThemeHex(_ raw: String) -> String {
    var hex = raw.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
    if hex.hasPrefix("#") { hex.removeFirst() }
    return "#" + hex
}

func resolveThemeColorSelectionSpec(hue: Float, saturation: Float, brightness: Float, pendingHex: String) -> ThemeColorSelectionSpec {
    let h = min(max(hue, 0), 360)
    let s = min(max(saturation, 0), 1)
    let v = min(max(brightness, 0), 1)
    return ThemeColorSelectionSpec(hueDegrees: h, saturation: s, brightness: v, pendingHex: pendingHex, isHexValid: isValidThemeCustomColorHex(pendingHex), saturationPercent: Int((s * 100).rounded()), brightnessPercent: Int((v * 100).rounded()), hueDegreesRounded: Int(h.rounded()))
}