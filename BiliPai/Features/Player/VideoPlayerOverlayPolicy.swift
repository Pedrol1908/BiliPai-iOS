import Foundation

/// 上游 video/ui/overlay/VideoPlayerOverlay.kt 的 Swift 对照：播放器覆盖层策略（分集入口显隐：页数>1 或存在季剧集或存在外部播放列表，relatedVideosCount 不参与；结束抽屉可见时消费背景手势；投屏 URL 为空则关闭投屏弹窗；投屏生效进度与播放态在插件投屏活跃时取插件值否则取本地；投屏媒体签名 aid/cid/quality/videoUrl/audioUrl，媒体源变化后仅当插件存在、路由存在、插件活跃且签名存在并与当前不同才重载；投屏时长优先取 timelengthMs、否则取 dash 秒数乘 1000；内联进度轮询间隔：高频 100ms、控件可见且播放中 200ms、否则 1000ms；播放按钮态：已结束为否，否则播放中或（playWhenReady 且处于缓冲或存在待续播 seek）；缓冲圈：未渲染首帧或转场抑制时不显示，否则缓冲且 playWhenReady 且非切画质；全屏锁定按钮 LOCKED/UNLOCKED 图标与 已锁定/未锁定 描述及高亮；底部常驻进度条按 BottomProgressBehavior 四态；内联控件自动隐藏需可见、播放中、非拖动、无浮层；控件隐藏时取消拖动需非 tabletop 可见；在线人数按开关显示或空串；拖动续播过渡宽限 350ms）。
let VIDEO_PLAYER_OVERLAY_SPEC_SEEK_RESUME_TRANSITION_GRACE_MS: Int64 = 350

struct VideoPlayerOverlaySpecCastSignature: Equatable {
    let aid: Int64
    let cid: Int64
    let quality: Int
    let videoUrl: String
    var audioUrl: String = ""
}

struct VideoPlayerOverlaySpecFullscreenLockVisual: Equatable {
    let icon: String
    let contentDescription: String
    let highlighted: Bool
}

enum VideoPlayerOverlaySpecBottomProgressBehavior: String, CaseIterable {
    case alwaysShow = "ALWAYS_SHOW"
    case alwaysHide = "ALWAYS_HIDE"
    case onlyShowFullscreen = "ONLY_SHOW_FULLSCREEN"
    case onlyHideFullscreen = "ONLY_HIDE_FULLSCREEN"
}

func shouldShowEpisodeEntryFromVideoData(relatedVideosCount: Int, hasSeasonEpisodes: Bool, pagesCount: Int, hasExternalPlaylist: Bool = false) -> Bool {
    pagesCount > 1 || hasSeasonEpisodes || hasExternalPlaylist
}

func shouldConsumeBackgroundGesturesForEndDrawer(endDrawerVisible: Bool) -> Bool {
    endDrawerVisible
}

func shouldDismissCastDialogOnUrlFailure(castUrl: String?) -> Bool {
    castUrl?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true
}

func buildCastMediaSourceSignature(currentAid: Int64, cid: Int64, currentQuality: Int, currentVideoUrl: String, currentAudioUrl: String = "") -> VideoPlayerOverlaySpecCastSignature {
    VideoPlayerOverlaySpecCastSignature(aid: currentAid, cid: cid, quality: currentQuality, videoUrl: currentVideoUrl, audioUrl: currentAudioUrl)
}

func shouldReloadActiveCastAfterMediaSourceChange(activePluginExists: Bool, activeRouteExists: Bool, pluginActive: Bool, currentSignature: VideoPlayerOverlaySpecCastSignature, lastCastSignature: VideoPlayerOverlaySpecCastSignature?) -> Bool {
    if !activePluginExists || !activeRouteExists || !pluginActive || lastCastSignature == nil { return false }
    return currentSignature != lastCastSignature
}

func resolveCastDashDurationMs(timelengthMs: Int64, dashDurationSec: Int) -> Int64 {
    if timelengthMs > 0 { return timelengthMs }
    if dashDurationSec > 0 { return Int64(dashDurationSec) * 1_000 }
    return 0
}

func resolveInlineVideoOverlayProgressPollingIntervalMs(controlsVisible: Bool, isPlaying: Bool, highFrequencyProgressActive: Bool) -> Int64 {
    if highFrequencyProgressActive { return 100 }
    if controlsVisible && isPlaying { return 200 }
    return 1_000
}

func resolveVideoPlayerOverlayPlaybackButtonPlayingState(isPlaying: Bool, playWhenReady: Bool, playbackState: Int, hasPendingSeekResume: Bool = false) -> Bool {
    if playbackState == 4 { return false }
    return isPlaying || (playWhenReady && (playbackState == 2 || hasPendingSeekResume))
}

func shouldShowBufferingIndicator(isBuffering: Bool, isQualitySwitching: Bool, playWhenReady: Bool, hasRenderedFirstFrame: Bool = true, suppressTransientOverlays: Bool = false) -> Bool {
    if !hasRenderedFirstFrame { return false }
    if suppressTransientOverlays { return false }
    return isBuffering && playWhenReady && !isQualitySwitching
}

func resolveFullscreenLockButtonVisualState(isScreenLocked: Bool) -> VideoPlayerOverlaySpecFullscreenLockVisual {
    isScreenLocked
        ? VideoPlayerOverlaySpecFullscreenLockVisual(icon: "LOCKED", contentDescription: "已锁定", highlighted: true)
        : VideoPlayerOverlaySpecFullscreenLockVisual(icon: "UNLOCKED", contentDescription: "未锁定", highlighted: false)
}

func shouldShowPersistentBottomProgressBar(controlsVisible: Bool, isFullscreen: Bool, behavior: VideoPlayerOverlaySpecBottomProgressBehavior) -> Bool {
    if controlsVisible { return false }
    switch behavior {
    case .alwaysShow: return true
    case .alwaysHide: return false
    case .onlyShowFullscreen: return isFullscreen
    case .onlyHideFullscreen: return !isFullscreen
    }
}

func shouldAutoHideInlineControlsAfterDelay(controlsVisible: Bool, isPlaying: Bool, isSeekScrubbing: Bool, floatingPanelVisible: Bool = false) -> Bool {
    controlsVisible && isPlaying && !isSeekScrubbing && !floatingPanelVisible
}

func shouldCancelSeekScrubWhenControlsHidden(controlsVisible: Bool, isSeekScrubbing: Bool, tabletopControlsVisible: Bool = false) -> Bool {
    !controlsVisible && !tabletopControlsVisible && isSeekScrubbing
}

func resolveDisplayedOnlineCount(onlineCount: String, showOnlineCount: Bool) -> String {
    showOnlineCount ? onlineCount : ""
}