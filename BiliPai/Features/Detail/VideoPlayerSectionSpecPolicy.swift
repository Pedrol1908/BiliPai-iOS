import Foundation

/// 上游 video/ui/section/VideoPlayerSectionPolicy.kt 的 Swift 对照：播放器分区策略（初始控件可见性 false 与初始 chrome 自动隐藏已处理 true；手势模式 VideoGestureMode 六态 None/Brightness/Volume/Seek/SwipeToFullscreen/SwipeSwitchEpisode；播放卡顿日志阈值 700ms；开场封面加载 OpeningCoverLoad；封面淡入 200ms 与表面揭示 140ms；长按倍速解锁保持 1000ms；长按倍速锁定区域高度 96dp；前台表面恢复延迟 80ms 与超时 1200ms；封面圆角、字幕底部偏移、长按锁定灵敏度、锁定区域视觉与手势可定位时长解析）。
let VIDEO_PLAYER_SECTION_SPEC_INITIAL_CONTROLS_VISIBLE = false
let VIDEO_PLAYER_SECTION_SPEC_INITIAL_CHROME_AUTO_HIDE_HANDLED = true
let VIDEO_PLAYER_SECTION_SPEC_STALL_LOG_THRESHOLD_MS: Int64 = 700
let VIDEO_PLAYER_SECTION_SPEC_COVER_FADE_ENTER_DURATION_MS: Int = 200
let VIDEO_PLAYER_SECTION_SPEC_SURFACE_REVEAL_DURATION_MS: Int = 140
let VIDEO_PLAYER_SECTION_SPEC_LONG_PRESS_SPEED_UNLOCK_HOLD_MS: Int64 = 1_000
let VIDEO_PLAYER_SECTION_SPEC_LONG_PRESS_SPEED_LOCK_ZONE_HEIGHT_DP: Float = 96
let VIDEO_PLAYER_SECTION_SPEC_FOREGROUND_SURFACE_RECOVERY_DELAY_MS: Int64 = 80
let VIDEO_PLAYER_SECTION_SPEC_FOREGROUND_SURFACE_RECOVERY_TIMEOUT_MS: Int64 = 1_200

enum VideoPlayerSectionSpecGestureMode: String, CaseIterable {
    case none = "None"
    case brightness = "Brightness"
    case volume = "Volume"
    case seek = "Seek"
    case swipeToFullscreen = "SwipeToFullscreen"
    case swipeSwitchEpisode = "SwipeSwitchEpisode"
}

enum VideoPlayerSectionSpecOpeningCoverLoad: String {
    case idle = "Idle"
    case loading = "Loading"
    case loaded = "Loaded"
}

struct VideoPlayerSectionSpecLongPressSensitivity: Equatable {
    let unlockHoldMs: Int64
    let lockZoneHeightDp: Float
    let enabled: Bool
}

struct VideoPlayerSectionSpecLongPressZoneVisual: Equatable {
    let heightDp: Float
    let cornerRadiusDp: Float
    let alpha: Float
}

struct VideoPlayerSectionSpecGestureDecision: Equatable {
    let mode: VideoPlayerSectionSpecGestureMode
    let isHorizontal: Bool
    let shouldShowSeekPreview: Bool
}

func resolveVideoPlayerSectionSpecInteractionIdentity(accountGeneration: Int, episodeKey: String, entryId: Int) -> String {
    String(accountGeneration) + ":" + episodeKey + ":" + String(entryId)
}

func resolveVideoPlayerSectionSpecCoverCornerDp(widthDp: Float, heightDp: Float) -> Float {
    guard widthDp.isFinite, heightDp.isFinite, widthDp > 0, heightDp > 0 else { return 0 }
    return min(Float(12), min(widthDp, heightDp) * 0.04)
}

func resolveVideoPlayerSectionSpecSubtitleBottomOffsetPx(controlsVisible: Bool, bottomInsetPx: Float, baseOffsetPx: Float) -> Float {
    let base = max(Float(0), baseOffsetPx.isFinite ? baseOffsetPx : 0)
    let inset = max(Float(0), bottomInsetPx.isFinite ? bottomInsetPx : 0)
    return controlsVisible ? base + inset + 24 : base + inset
}

func resolveVideoPlayerSectionSpecLongPressSensitivity(zoneHeightDp: Float, screenHeightDp: Float, enabled: Bool) -> VideoPlayerSectionSpecLongPressSensitivity {
    let clamped = max(Float(0), min(zoneHeightDp.isFinite ? zoneHeightDp : 0, max(Float(0), screenHeightDp.isFinite ? screenHeightDp : 0)))
    return VideoPlayerSectionSpecLongPressSensitivity(unlockHoldMs: VIDEO_PLAYER_SECTION_SPEC_LONG_PRESS_SPEED_UNLOCK_HOLD_MS, lockZoneHeightDp: clamped, enabled: enabled)
}

func resolveVideoPlayerSectionSpecLongPressZoneVisual(zoneHeightDp: Float = VIDEO_PLAYER_SECTION_SPEC_LONG_PRESS_SPEED_LOCK_ZONE_HEIGHT_DP) -> VideoPlayerSectionSpecLongPressZoneVisual {
    VideoPlayerSectionSpecLongPressZoneVisual(heightDp: max(Float(0), zoneHeightDp), cornerRadiusDp: 16, alpha: 0.32)
}

func resolveVideoPlayerSectionSpecGestureSeekableDurationMs(durationMs: Int64, isLive: Bool) -> Int64 {
    guard !isLive, durationMs > 0 else { return 0 }
    return durationMs
}

func resolveVideoPlayerSectionSpecGestureDecision(axis: String, isLive: Bool, isLocked: Bool) -> VideoPlayerSectionSpecGestureDecision {
    if isLocked { return VideoPlayerSectionSpecGestureDecision(mode: .none, isHorizontal: false, shouldShowSeekPreview: false) }
    if axis == "horizontal" {
        return VideoPlayerSectionSpecGestureDecision(mode: .seek, isHorizontal: true, shouldShowSeekPreview: true)
    }
    if isLive { return VideoPlayerSectionSpecGestureDecision(mode: .swipeSwitchEpisode, isHorizontal: false, shouldShowSeekPreview: false) }
    return VideoPlayerSectionSpecGestureDecision(mode: .brightness, isHorizontal: false, shouldShowSeekPreview: false)
}

func shouldHandleVideoPlayerSectionSpecStallLog(stallMs: Int64) -> Bool {
    stallMs >= VIDEO_PLAYER_SECTION_SPEC_STALL_LOG_THRESHOLD_MS
}

func resolveVideoPlayerSectionSpecRecoveryDeadline(nowMs: Int64) -> Int64 {
    nowMs + VIDEO_PLAYER_SECTION_SPEC_FOREGROUND_SURFACE_RECOVERY_DELAY_MS + VIDEO_PLAYER_SECTION_SPEC_FOREGROUND_SURFACE_RECOVERY_TIMEOUT_MS
}