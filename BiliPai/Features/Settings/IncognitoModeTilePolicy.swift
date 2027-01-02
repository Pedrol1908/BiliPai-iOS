import Foundation

/// 上游 tile/IncognitoModeTileService.kt 的 Swift 对照：无痕模式快捷磁贴（一键切换不记录播放/搜索历史、同步到独立音频进程、锁屏需先解锁、重复点击取消旧任务）。
struct IncognitoTileSpec: Equatable {
    var label: String
    var active: Bool
    var text: String
    var requiresUnlockWhenLocked: Bool = true
    var syncsToPlaybackProcess: Bool = true
    var cancelsPreviousToggleJob: Bool = true
}

func resolveIncognitoTileSpec(privacyModeEnabled: Bool, isLocked: Bool) -> IncognitoTileSpec {
    let active = privacyModeEnabled
    return IncognitoTileSpec(label: active ? "无痕模式（开）" : "无痕模式（关）", active: active, text: active ? "无痕开启" : "无痕关闭", requiresUnlockWhenLocked: isLocked)
}

func shouldUnlockBeforeIncognitoToggle(isLocked: Bool) -> Bool { isLocked }
func shouldSyncIncognitoModeToPlaybackProcess() -> Bool { true }