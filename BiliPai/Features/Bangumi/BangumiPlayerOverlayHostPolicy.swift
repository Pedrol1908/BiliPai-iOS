import Foundation

/// 上游 bangumi/ui/player/BangumiPlayerOverlayHost.kt 的 Swift 对照：番剧播放器覆盖层宿主契约（接收视口宽、ExoPlayer、DanmakuManager、BangumiPlayerFeatures 功能集、seasonId/epId、标题/副标题/bvid/aid/cid、截图数据、封面与原视频/音频 URL、调试信息、可见性与全屏与锁屏状态、当前画质与可切画质表、登录/VIP 状态、画质/音质切换回调、倍速回调、返回/全屏/弹幕开关与弹幕不透明度/字号/速度/显示区域/是否合并重复与合并窗口/合并阈值回调、比例/分P/点赞/投币/截图/重载等交互；覆盖层使用共享 VideoPlayerOverlay 状态与动作；支持画质标签、可切画质 ID 过滤、分享标题、不支持动作提示与不喜欢动作显隐等策略；拖动触感用 SeekTickHapticPolicy。
let BANGUMI_OVERLAY_DEFAULT_OPACITY: Float = 0.8
let BANGUMI_OVERLAY_DEFAULT_FONT_SCALE: Float = 1.0
let BANGUMI_OVERLAY_DEFAULT_SPEED: Float = 1.0
let BANGUMI_OVERLAY_DEFAULT_DISPLAY_AREA: Float = 1.0

struct BangumiOverlayHostInputsSpec: Equatable {
    var viewportWidthDp: Int = 0
    var seasonId: Int64 = 0
    var epId: Int64 = 0
    var title: String = ""
    var subtitle: String = ""
    var bvid: String = ""
    var aid: Int64 = 0
    var cid: Int64 = 0
    var isVisible: Bool = true
    var isFullscreen: Bool = false
    var isScreenLocked: Bool = false
    var currentQuality: Int = 0
    var isLoggedIn: Bool = false
    var isVip: Bool = false
    var danmakuEnabled: Bool = true
    var isLiked: Bool = false
    var likeStatusKnown: Bool = false
    var coinCount: Int = 0
}

func resolveBangumiOverlayDanmakuTogglesSpec(danmakuEnabled: Bool, isVisible: Bool, isScreenLocked: Bool) -> Bool {
    danmakuEnabled && isVisible && !isScreenLocked
}

func shouldShowBangumiOverlayControlsSpec(isVisible: Bool, isFullscreen: Bool) -> Bool {
    isVisible
}

func resolveBangumiOverlayQuickSeekTargetMsSpec(currentPositionMs: Int64, deltaMs: Int64, durationMs: Int64) -> Int64 {
    guard durationMs > 0 else { return max(currentPositionMs, 0) }
    return min(max(currentPositionMs + deltaMs, 0), durationMs)
}

func resolveBangumiOverlayQualityLabelSpec(qualityId: Int, isLoggedIn: Bool, isVip: Bool, acceptedIds: [Int], acceptedDescriptions: [String]) -> String {
    if !acceptedIds.contains(qualityId) { return "" }
    if let idx = acceptedIds.firstIndex(of: qualityId), idx < acceptedDescriptions.count { return acceptedDescriptions[idx] }
    return "\(qualityId)"
}

func shouldOfferBangumiOverlayDislikeActionSpec(hasFeedbackReasons: Bool) -> Bool {
    hasFeedbackReasons
}

func resolveBangumiOverlayPlaybackSpeedListSpec() -> [Float] {
    [0.5, 0.75, 1.0, 1.25, 1.5, 2.0]
}

func resolveBangumiOverlayDanmakuSettingPatchSpec(opacity: Float, fontScale: Float, speed: Float, displayArea: Float) -> (opacity: Float, fontScale: Float, speed: Float, displayArea: Float) {
    (opacity, fontScale, speed, displayArea)
}

func shouldShowBangumiOverlayPageListSpec(pageCount: Int) -> Bool {
    pageCount > 1
}

func shouldEnableBangumiOverlayPageStepSpec(currentPageIndex: Int, pageCount: Int, step: Int) -> Bool {
    let target = currentPageIndex + step
    return target >= 0 && target < pageCount
}

func shouldAllowBangumiOverlayLockToggleSpec(isFullscreen: Bool) -> Bool {
    isFullscreen
}

func shouldShowBangumiOverlayLikeActionSpec(likeStatusKnown: Bool) -> Bool {
    likeStatusKnown
}

func shouldShowBangumiOverlayCoinActionSpec(coinCount: Int) -> Bool {
    coinCount >= 0
}

func resolveBangumiUnsupportedActionMessageSpec(kind: String) -> String {
    kind == "coin" ? "bangumi_overlay_coin_unsupported" : "bangumi_overlay_action_unsupported"
}

func resolveBangumiOverlayPageStepDirectionSpec(step: Int) -> String {
    step < 0 ? "previous" : "next"
}

func resolveBangumiOverlayScreenOrientationFullscreenSpec(isFullscreen: Bool) -> Bool {
    isFullscreen
}

func shouldEnableBangumiOverlayShareSpec(aid: Int64) -> Bool {
    aid > 0
}

func resolveBangumiOverlayEpisodeKeySpec(seasonId: Int64, epId: Int64) -> String {
    "\(seasonId):\(epId)"
}

func shouldResetBangumiOverlayOnEpisodeChangeSpec(epChanged: Bool) -> Bool {
    epChanged
}

func resolveBangumiOverlayQualitySwitchGuardSpec(targetQuality: Int, currentQuality: Int, isLoggedIn: Bool) -> Bool {
    targetQuality != currentQuality && !isLoggedIn || targetQuality == currentQuality
}

func shouldShowBangumiOverlayDebugInfoSpec(debugInfoAvailable: Bool) -> Bool {
    debugInfoAvailable
}

func resolveBangumiOverlaySeekHapticMinIntervalMsSpec() -> Int {
    60
}

func shouldUseBangumiOverlaySeekSessionSpec(isScrubbing: Bool) -> Bool {
    isScrubbing
}

func shouldCommitBangumiOverlaySeekOnEndSpec(hasCommitPosition: Bool, dragTargetMs: Int64) -> Int64 {
    hasCommitPosition ? dragTargetMs : max(dragTargetMs, 0)
}

func shouldCancelBangumiOverlaySeekSpec(dragInProgress: Bool) -> Bool {
    dragInProgress
}