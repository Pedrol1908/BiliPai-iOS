import Foundation

/// 上游 tile/BackgroundAudioTileService.kt 的 Swift 对照：后台听视频快捷磁贴（当前播放态切换图标、点击播放/暂停、隐私锁拦截、超时提示与取消透传）。
struct BackgroundAudioTileSpec: Equatable {
    var active: Bool
    var label: String
    var iconName: String
    var blockedByPrivacyLock: Bool
    var timeoutMs: Int64 = 3000
}

func resolveBackgroundAudioTileSpec(isPlaying: Bool, privacyLocked: Bool, privacyLockBlocksTile: Bool = true) -> BackgroundAudioTileSpec {
    BackgroundAudioTileSpec(active: isPlaying, label: isPlaying ? "暂停听视频" : "继续听视频", iconName: isPlaying ? "pause" : "play_arrow", blockedByPrivacyLock: privacyLocked && privacyLockBlocksTile)
}

func resolveBackgroundAudioTileClickAction(_ spec: BackgroundAudioTileSpec) -> String {
    if spec.blockedByPrivacyLock { return "BLOCKED" }
    return spec.active ? "PAUSE" : "PLAY"
}

func shouldShowBackgroundAudioTileTimeoutToast(timedOut: Bool) -> Bool { timedOut }
func shouldPropagateBackgroundAudioTileCancellation() -> Bool { true }