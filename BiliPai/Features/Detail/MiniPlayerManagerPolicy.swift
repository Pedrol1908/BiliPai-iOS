import Foundation

/// 上游 video/player/MiniPlayerManager.kt 的 Swift 对照：小窗播放管理器策略（通知 id 1002；前台启动防抖 1500ms、用户离开提示窗口 1500ms、分离音频轨道延迟禁用 20s；媒体会话命令 SKIP_TO_PREVIOUS/SKIP_TO_NEXT；应用内小窗：离开停止且非用户强制时禁用，模式支持或用户强制且活跃且非跳转视频页；系统画中画需会话覆盖或后台播放开启且模式支持且活跃；后台音频续播：非活跃否；听视频宿主活跃且非导航离开且非 PiP 过渡且会话未禁用则允许；导航离开且配置离开即停则否；后台播放偏好或会话覆盖关闭则否；等待 PiP 且模式支持系统 PiP 则由 PiP 接管不切纯音频；PiP 过渡判定为系统 PiP 活跃或存在待处理播放路由 PiP；音频焦点按开关；音频正在播放条保持条件为听视频宿主活跃或（会话活跃且条启用）；导航离开清通知条件为离开即停；导航离开按 bvid 匹配：任意一侧为空即处理，否则相等才处理；后台常量：短时浅色 5s、暂停后释放延迟 10s、长闲置拆除 120s；重后台视频优化与进入后台禁用/恢复视频轨道、保留后台音频会话、清视频表面、空闲停止、进入后台修剪弹幕缓存、回前台刷新视频帧与触发播放恢复等一系列判定）。
let MINI_PLAYER_MANAGER_SPEC_NOTIFICATION_ID = 1002
let MINI_PLAYER_MANAGER_SPEC_FOREGROUND_START_DEBOUNCE_MS: Int64 = 1_500
let MINI_PLAYER_MANAGER_SPEC_USER_LEAVE_HINT_WINDOW_MS: Int64 = 1_500
let MINI_PLAYER_MANAGER_SPEC_DETACHED_VIDEO_TRACK_DISABLE_DELAY_MS: Int64 = 20_000
let MINI_PLAYER_MANAGER_SPEC_SHORT_BACKGROUND_LIGHT_MODE_MS: Int64 = 5_000
let MINI_PLAYER_MANAGER_SPEC_BACKGROUND_PAUSED_RELEASE_DELAY_MS: Int64 = 10_000
let MINI_PLAYER_MANAGER_SPEC_BACKGROUND_LONG_IDLE_TEARDOWN_DELAY_MS: Int64 = 120_000
let MINI_PLAYER_MANAGER_SPEC_SESSION_COMMAND_SKIP_TO_PREVIOUS = "SKIP_TO_PREVIOUS"
let MINI_PLAYER_MANAGER_SPEC_SESSION_COMMAND_SKIP_TO_NEXT = "SKIP_TO_NEXT"

struct MiniPlayerManagerSpecModeCaps: Equatable {
    let supportsInAppMiniPlayer: Bool
    let supportsSystemPip: Bool
}

struct MiniPlayerManagerSpecBackgroundInputs: Equatable {
    let backgroundPlaybackEnabled: Bool
    let isActive: Bool
    let isLeavingByNavigation: Bool
    let stopPlaybackOnExit: Bool
    var shouldKeepPlaybackForPipTransition: Bool = false
    var keepForAudioNowPlaying: Bool = false
    var sessionOverride: Bool? = nil
    var isAudioModeHostActive: Bool = false
}

func shouldShowInAppMiniPlayerByPolicy(mode: MiniPlayerManagerSpecModeCaps, isActive: Bool, isNavigatingToVideo: Bool, stopPlaybackOnExit: Bool, forcedByUser: Bool = false) -> Bool {
    if stopPlaybackOnExit && !forcedByUser { return false }
    return (mode.supportsInAppMiniPlayer || forcedByUser) && isActive && !isNavigatingToVideo
}

func shouldEnterPipByPolicy(mode: MiniPlayerManagerSpecModeCaps, isActive: Bool, stopPlaybackOnExit: Bool, backgroundPlaybackEnabled: Bool = true, sessionOverride: Bool? = nil) -> Bool {
    if !(sessionOverride ?? backgroundPlaybackEnabled) { return false }
    return mode.supportsSystemPip && isActive
}

func shouldContinueBackgroundAudioByPolicy(inputs: MiniPlayerManagerSpecBackgroundInputs, mode: MiniPlayerManagerSpecModeCaps) -> Bool {
    if !inputs.isActive { return false }
    if inputs.isAudioModeHostActive && !inputs.isLeavingByNavigation && !inputs.shouldKeepPlaybackForPipTransition && inputs.sessionOverride != false { return true }
    if inputs.isLeavingByNavigation && inputs.stopPlaybackOnExit { return false }
    if !(inputs.sessionOverride ?? inputs.backgroundPlaybackEnabled) { return false }
    if inputs.shouldKeepPlaybackForPipTransition && mode.supportsSystemPip { return false }
    return true
}

func shouldKeepPlaybackForPipTransition(isSystemPipActive: Bool, hasPendingPlaybackRoutePip: Bool) -> Bool {
    isSystemPipActive || hasPendingPlaybackRoutePip
}

func resolveHandleAudioFocusByPolicy(audioFocusEnabled: Bool) -> Bool {
    audioFocusEnabled
}

func shouldKeepPlaybackForAudioNowPlayingBar(sessionActive: Bool, barEnabled: Bool = true, isAudioModeHostActive: Bool = false) -> Bool {
    isAudioModeHostActive || (sessionActive && barEnabled)
}

func shouldClearPlaybackNotificationOnNavigationExit(stopPlaybackOnExit: Bool) -> Bool {
    stopPlaybackOnExit
}

func shouldHandleNavigationLeaveForBvid(expectedBvid: String?, currentBvid: String?) -> Bool {
    let expected = (expectedBvid ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    let current = (currentBvid ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    if expected.isEmpty || current.isEmpty { return true }
    return expected == current
}

func shouldResumePlaybackOnMiniPlayerEntry(isPlaying: Bool, playWhenReady: Bool, playbackState: Int) -> Bool {
    isPlaying || (playWhenReady && (playbackState == 2 || playbackState == 3))
}

func shouldTeardownLongIdleBackgroundPlayer(backgroundDurationMs: Int64, isPaused: Bool) -> Bool {
    isPaused && backgroundDurationMs >= MINI_PLAYER_MANAGER_SPEC_BACKGROUND_LONG_IDLE_TEARDOWN_DELAY_MS
}

func shouldReleasePausedBackgroundPlayback(backgroundPausedMs: Int64) -> Bool {
    backgroundPausedMs >= MINI_PLAYER_MANAGER_SPEC_BACKGROUND_PAUSED_RELEASE_DELAY_MS
}

func shouldDisableVideoTrackOnEnterBackground(isBackground: Bool, hasActivePlayback: Bool) -> Bool {
    isBackground && hasActivePlayback
}

func shouldRestoreVideoTrackOnEnterForeground(isForeground: Bool, videoTrackDisabled: Bool) -> Bool {
    isForeground && videoTrackDisabled
}

func shouldClearVideoSurfaceOnEnterBackground(isBackground: Bool, isInPip: Bool) -> Bool {
    isBackground && !isInPip
}

func shouldTrimDanmakuCachesOnEnterBackground(isBackground: Bool) -> Bool {
    isBackground
}

func shouldForceHeavyBackgroundVideoOptimizationOnTrimLevel(trimLevel: Int) -> Bool {
    trimLevel >= 2
}