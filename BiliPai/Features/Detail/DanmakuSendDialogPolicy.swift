import Foundation

/// 上游 video/ui/components/DanmakuSendDialog.kt 的 Swift 对照：弹幕发送选择态（颜色回退白色 16777215、模式回退 1、字号回退 25、VIP 渐变保留）。
struct DanmakuSendSelectionStateSpec: Equatable {
    var color: Int
    var mode: Int
    var fontSize: Int
}

func resolveDanmakuSendSelectionState(initialColor: Int, initialMode: Int, initialFontSize: Int, colorOptions: [Int], modeOptions: [Int], fontSizeOptions: [Int]) -> DanmakuSendSelectionStateSpec {
    let fallbackColor = colorOptions.contains(16777215) ? 16777215 : (colorOptions.first ?? 16777215)
    let fallbackMode = modeOptions.contains(1) ? 1 : (modeOptions.first ?? 1)
    let fallbackFontSize = fontSizeOptions.contains(25) ? 25 : (fontSizeOptions.first ?? 25)
    let colorValid = colorOptions.contains(initialColor) || (0...0xFFFFFF).contains(initialColor) || initialColor == DANMAKU_SEND_VIP_GRADUAL_COLOR
    return DanmakuSendSelectionStateSpec(color: colorValid ? initialColor : fallbackColor, mode: modeOptions.contains(initialMode) ? initialMode : fallbackMode, fontSize: fontSizeOptions.contains(initialFontSize) ? initialFontSize : fallbackFontSize)
}

func isDanmakuCustomColorValid(_ color: Int) -> Bool { (0...0xFFFFFF).contains(color) && color != DANMAKU_SEND_VIP_GRADUAL_COLOR }