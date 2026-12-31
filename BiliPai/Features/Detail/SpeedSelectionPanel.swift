import Foundation

/// 上游 SpeedSelectionPanel.kt 的 Swift 对照：播放倍速按钮文案格式化（1.0 显示倍速/正常，其余显示倍速值）。
enum PlaybackSpeed {
    static func formatSpeed(_ speed: Float) -> String {
        speed == 1 ? "倍速" : formatPlaybackSpeed(speed)
    }

    static func formatSpeedFull(_ speed: Float) -> String {
        speed == 1 ? "正常" : formatPlaybackSpeed(speed)
    }

    private static func formatPlaybackSpeed(_ speed: Float) -> String {
        if speed == speed.rounded() { return String(format: "%.1fx", speed) }
        var text = String(format: "%.2fx", speed)
        while text.contains(".") && (text.hasSuffix("0x") || text.hasSuffix("0")) && !text.hasSuffix(".0x") {
            if text.hasSuffix("0x") { text.remove(at: text.index(text.endIndex, offsetBy: -2)); if !text.contains(".") { break } } else { break }
        }
        return text
    }
}