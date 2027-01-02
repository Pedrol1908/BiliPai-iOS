import Foundation

/// 上游 video/ui/components/DanmakuColorOptions.kt 的 Swift 对照：弹幕颜色选择（预设色板 + 自定义取色、%06X 十六进制文本、选中态与无障碍描述、自适应换行）。
let DANMAKU_COLOR_PRESET_PALETTE: [UInt32] = [0xFFFFFF, 0xFE0302, 0xFF7204, 0xFFAA00, 0xFFFF00, 0x00CD00, 0x019899, 0x4266BE, 0x89D5FF, 0xCC0273, 0x222222, 0x9B9B9B]

func resolveDanmakuColorHexText(_ color: UInt32) -> String {
    String(format: "#%06X", color & 0xFFFFFF)
}

func resolveDanmakuColorOptions(presetColors: [UInt32] = DANMAKU_COLOR_PRESET_PALETTE, selectedColor: UInt32) -> [(color: UInt32, hex: String, selected: Bool)] {
    let all = presetColors.contains(selectedColor) ? presetColors : presetColors + [selectedColor]
    return all.map { ($0, resolveDanmakuColorHexText($0), $0 == selectedColor) }
}

func resolveDanmakuColorContentDescription(_ color: UInt32) -> String { "弹幕颜色 \(resolveDanmakuColorHexText(color))" }
func shouldShowCustomDanmakuColorChip(isCustomColor: Bool) -> Bool { true }