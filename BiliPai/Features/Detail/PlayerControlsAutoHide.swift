import Foundation

/// 上游 PlayerControlsAutoHide.kt 的 Swift 对照：播放器控件自动隐藏超时选择（-1 永不、8/15/30 秒、其余默认）。
func resolvePlayerControlsTimeoutMillis(selection: Int, defaultMillis: Int64) -> Int64? {
    if selection == -1 { return nil }
    if selection == 8 || selection == 15 || selection == 30 { return Int64(selection) * 1000 }
    return defaultMillis
}