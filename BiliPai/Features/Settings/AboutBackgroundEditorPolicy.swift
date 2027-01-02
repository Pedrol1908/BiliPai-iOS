import Foundation

/// 上游 settings/ui/AboutBackgroundEditor.kt 的 Swift 对照：关于页背景编辑器（纯色/渐变/图片类型、模糊与压暗范围、实时预览、恢复默认与 IME 适配）。
struct AboutBackgroundEditorSpec: Equatable {
    var backgroundKind: String
    var colorHex: String
    var blurDp: Float
    var dimPercent: Int
    var canReset: Bool
    var appliesImePadding: Bool = true
    var supportsImageBackground: Bool = true
}

func resolveAboutBackgroundEditorSpec(kind: String, colorArgb: UInt32, blurDp: Float, dimPercent: Int, defaultColorArgb: UInt32) -> AboutBackgroundEditorSpec {
    let hex = String(format: "#%08X", colorArgb)
    let defaultHex = String(format: "#%08X", defaultColorArgb)
    return AboutBackgroundEditorSpec(backgroundKind: kind, colorHex: hex, blurDp: min(max(blurDp, 0), 48), dimPercent: min(max(dimPercent, 0), 80), canReset: hex != defaultHex || blurDp > 0 || dimPercent > 0)
}

func shouldConfirmDiscardAboutBackgroundEdits(isDirty: Bool) -> Bool { isDirty }