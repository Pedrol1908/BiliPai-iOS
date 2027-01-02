import Foundation

/// 上游 video/ui/components/PlayerSubtitleSettingsPanel.kt 的 Swift 对照：字幕设置面板（显示模式、字号缩放、颜色、描边、背景透明度、底部偏移与恢复默认）。
struct PlayerSubtitleSettingsPanelSpec: Equatable {
    var displayMode: String
    var fontSizeScale: Float
    var textColorArgb: UInt32
    var outlineEnabled: Bool
    var backgroundAlpha: Float
    var bottomOffsetDp: Float
    var canReset: Bool
    var canSelectFont: Bool = true
}

func resolvePlayerSubtitleSettingsPanelSpec(displayMode: String, fontSizeScale: Float, textColorArgb: UInt32, outlineEnabled: Bool, backgroundAlpha: Float, bottomOffsetDp: Float) -> PlayerSubtitleSettingsPanelSpec {
    let mode = ["OFF", "PRIMARY_ONLY", "SECONDARY_ONLY", "BILINGUAL"].contains(displayMode) ? displayMode : "OFF"
    let scale = min(max(fontSizeScale, 0.6), 2)
    let alpha = min(max(backgroundAlpha, 0), 1)
    let offset = min(max(bottomOffsetDp, 0), 240)
    return PlayerSubtitleSettingsPanelSpec(displayMode: mode, fontSizeScale: scale, textColorArgb: textColorArgb, outlineEnabled: outlineEnabled, backgroundAlpha: alpha, bottomOffsetDp: offset, canReset: mode != "OFF" || abs(scale - 1) > 0.01 || alpha > 0 || offset > 0 || !outlineEnabled)
}

func shouldApplySubtitleSettingsImmediatelyOnChange() -> Bool { true }