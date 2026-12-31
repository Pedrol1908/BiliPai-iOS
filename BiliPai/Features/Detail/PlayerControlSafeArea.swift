import Foundation

/// 上游 PlayerControlSafeArea.kt 的 Swift 对照：全屏竖屏隐藏状态栏时是否仍为刘海/开孔预留顶部安全区。
func shouldReserveHiddenPlayerStatusBar(isFullscreen: Bool, isPortrait: Bool) -> Bool {
    isFullscreen && isPortrait
}