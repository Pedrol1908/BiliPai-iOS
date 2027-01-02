import Foundation

/// 上游 video/screen/AudioModeScreen.kt 的 Swift 对照：听视频（音频模式）页（播放模式标签：SEQUENTIAL 顺序播放 w10v_play_mode_seq、SHUFFLE 随机播放 w10v_play_mode_shuffle、REPEAT_ONE 单曲循环 w10v_play_mode_repeat_one、REPEAT_ALL 列表循环 w10v_play_mode_repeat_all；液态播放模式控件仅当 Android 原生液态玻璃开启时启用；使用 rememberVideoPlayerState 与 VideoPlaybackViewModel 的播放态与互动种子/补充种子；播放诊断 AudioModePlaybackDiagnostics；与 AudioNowPlayingSession、MiniPlayerManager 联动；支持睡眠定时弹窗（AppDurationPicker）、定时输入与确认；进入画中画（PictureInPictureParams 按宽高比 Rational）与方向请求按显示角色/折叠姿态释放锁；界面含顶部返回 MusicBackButton、专辑封面旋转/进度、播放控制与模式切换；离开时释放 DisposableEffect 资源）。
let AUDIO_MODE_PIP_MIN_WIDTH = 1
let AUDIO_MODE_PIP_MIN_HEIGHT = 1

func resolveAudioPlayModeLabelKeySpec(mode: String) -> String {
    switch mode {
    case "SEQUENTIAL": return "w10v_play_mode_seq"
    case "SHUFFLE": return "w10v_play_mode_shuffle"
    case "REPEAT_ONE": return "w10v_play_mode_repeat_one"
    case "REPEAT_ALL": return "w10v_play_mode_repeat_all"
    default: return "w10v_play_mode_seq"
    }
}

func resolveAudioPlayModeFallbackLabelSpec(mode: String) -> String {
    switch mode {
    case "SEQUENTIAL": return "顺序播放"
    case "SHUFFLE": return "随机播放"
    case "REPEAT_ONE": return "单曲循环"
    case "REPEAT_ALL": return "列表循环"
    default: return "顺序播放"
    }
}

func shouldUseAudioModeLiquidPlayModeControlSpec(supportsIndependentLiquidGlass: Bool, androidNativeLiquidGlassEnabled: Bool) -> Bool {
    androidNativeLiquidGlassEnabled
}

func resolveAudioModeNextPlayModeSpec(current: String) -> String {
    switch current {
    case "SEQUENTIAL": return "SHUFFLE"
    case "SHUFFLE": return "REPEAT_ONE"
    case "REPEAT_ONE": return "REPEAT_ALL"
    default: return "SEQUENTIAL"
    }
}

func shouldReleaseOrientationLockOnDisplayRoleChangeSpec(displayRoleChanged: Bool) -> Bool {
    displayRoleChanged
}

func resolveAudioModePipRationalSpec(videoWidth: Int, videoHeight: Int) -> (width: Int, height: Int) {
    guard videoWidth > 0, videoHeight > 0 else { return (16, 9) }
    return (videoWidth, videoHeight)
}

func shouldStartAudioModeSleepTimerSpec(durationMs: Int64) -> Bool {
    durationMs > 0
}

func resolveAudioModeSleepTimerRemainingSpec(targetMs: Int64, nowMs: Int64) -> Int64 {
    max(targetMs - nowMs, 0)
}

func shouldPauseAudioModeOnSleepTimerEndSpec(remainingMs: Int64, isPlaying: Bool) -> Bool {
    remainingMs <= 0 && isPlaying
}

func shouldShowAudioModeTimerDialogSpec(dialogRequested: Bool) -> Bool {
    dialogRequested
}

func resolveAudioModeProgressFractionSpec(positionMs: Int64, durationMs: Int64) -> Float {
    guard durationMs > 0 else { return 0 }
    return min(max(Float(positionMs) / Float(durationMs), 0), 1)
}

func shouldUseAudioModeCoverRotationSpec(isPlaying: Bool) -> Bool {
    isPlaying
}

func resolveAudioModeEngagementSeedSpec(hasSeed: Bool) -> Bool {
    hasSeed
}

func shouldHandleAudioModeBackSpec() -> Bool {
    true
}

func shouldShowAudioModeQueueActionSpec() -> Bool {
    true
}

func resolveAudioModeDurationPickerUnitSpec() -> String {
    "MINUTE"
}

func shouldShowAudioModeDiagnosticsSpec(diagnosticsEnabled: Bool) -> Bool {
    diagnosticsEnabled
}

func resolveAudioModePipActionSpec(sdkInt: Int, hasVideo: Bool) -> String {
    (sdkInt >= 26 && hasVideo) ? "enterPip" : "none"
}

func shouldUpdateAudioModeNotificationSpec(stateChanged: Bool) -> Bool {
    stateChanged
}

func shouldRestoreAudioModeAfterPipSpec(fromPip: Bool) -> Bool {
    fromPip
}

func resolveAudioModeCoverShapeSpec() -> String {
    "RoundedCornerShape"
}

func shouldUseAudioModeStatusBarsPaddingSpec() -> Bool {
    true
}

func shouldKeepAudioModePlayerAliveSpec() -> Bool {
    true
}

func resolveAudioModePositionUpdateIntervalMsSpec() -> Int {
    500
}

func shouldClearAudioModeTimerOnFinishSpec() -> Bool {
    true
}

func resolveAudioModeHeaderTitleResourceSpec() -> String {
    "w10v_audio_mode_title"
}

func shouldShowAudioModeLyricEntrySpec(hasLyrics: Bool) -> Bool {
    hasLyrics
}

func resolveAudioModePlaybackSpeedDefaultSpec() -> Float {
    1.0
}

func shouldHandleAudioModeMediaButtonSpec() -> Bool {
    true
}

func shouldPauseAudioModeWhenBackgroundWithoutSessionSpec(hasSession: Bool) -> Bool {
    !hasSession
}

func shouldIgnoreAudioModeSeekWhileLoadingSpec(isLoading: Bool) -> Bool {
    isLoading
}

func shouldShowAudioModeLoadingIndicatorSpec(isLoading: Bool) -> Bool {
    isLoading
}

func resolveAudioModeSeekStepMsSpec() -> Int64 {
    15000
}

func shouldResetAudioModeStateOnVideoChangeSpec(videoChanged: Bool) -> Bool {
    false
}

func shouldUseAudioModeImmersiveUiSpec() -> Bool {
    true
}