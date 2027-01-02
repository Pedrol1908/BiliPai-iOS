import Foundation

/// 上游 video/screen/VideoDetailPlayerSettingsOverlayAdapter.kt 的 Swift 对照：详情播放设置浮层适配（画质切换失败弹窗开关、播放器诊断日志、全屏/竖屏全屏/平板弹幕样式作用域）。
struct VideoDetailPlayerSettingsOverlaySpec: Equatable {
    var isFullscreenMode: Bool
    var isPortraitFullscreen: Bool
    var playerDiagnosticLoggingEnabled: Bool
    var qualitySwitchFailureDialogEnabled: Bool
    var showsQualitySwitchFailureDialog: Bool
    var danmakuSettingsScope: String
}

func resolveVideoDetailPlayerSettingsOverlaySpec(isFullscreenMode: Bool, isPortraitFullscreen: Bool, playerDiagnosticLoggingEnabled: Bool, qualitySwitchFailureDialogEnabled: Bool, hasQualitySwitchFailure: Bool, usesTabletDanmakuStyle: Bool) -> VideoDetailPlayerSettingsOverlaySpec {
    let scope: String
    if usesTabletDanmakuStyle { scope = "TABLET" } else if isPortraitFullscreen { scope = "PORTRAIT_FULLSCREEN" } else if isFullscreenMode { scope = "FULLSCREEN" } else { scope = "INLINE" }
    return VideoDetailPlayerSettingsOverlaySpec(isFullscreenMode: isFullscreenMode, isPortraitFullscreen: isPortraitFullscreen, playerDiagnosticLoggingEnabled: playerDiagnosticLoggingEnabled, qualitySwitchFailureDialogEnabled: qualitySwitchFailureDialogEnabled, showsQualitySwitchFailureDialog: qualitySwitchFailureDialogEnabled && hasQualitySwitchFailure, danmakuSettingsScope: scope)
}

func shouldShowQualitySwitchFailureDialog(dialogEnabled: Bool, hasFailure: Bool) -> Bool { dialogEnabled && hasFailure }