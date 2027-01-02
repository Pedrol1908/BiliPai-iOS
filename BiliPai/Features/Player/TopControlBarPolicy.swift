import Foundation

/// 上游 video/ui/overlay/TopControlBar.kt 的 Swift 对照：播放器顶栏（含返回、标题、UP 主与关注按钮（rememberFollowActionWithConfirmation 二次确认与 followActionAnchor 锚点）、在线人数 VideoOnlineCountLabel、电量与电量图标、Wi-Fi/流量提示与时间；标题过长用 basicMarquee 滚动；按钮点击都有 appActionWithFeedback 触觉；支持横竖屏配置差异；关注/点赞/点踩/评论/收藏用 selected 语义；收藏菜单用 favoriteFolderMenuSource 与 appGlassMenuSource 锚定；投票与音频/画质/弹幕设置/发送弹幕图标使用 PiliPlusDanmakuGlyph/SettingsIcon/SendIcon；画中画入口用 LocalPlayerPipEntryAction 与 PlayerPipEntryAction；图标尺寸按最小交互 ComponentSize 与 Layout 自定义；使用 produceState 监听电池广播（ACTION_BATTERY_CHANGED 含 EXTRA_LEVEL/EXTRA_STATUS 充电判断）；字体带阴影绘制以提升可读性）。
let TOP_BAR_DEFAULT_HEIGHT_DP: Float = 48
let TOP_BAR_ICON_SIZE_DP: Float = 22
let TOP_BAR_TITLE_MAX_WIDTH_DP: Float = 240
let TOP_BAR_SCRIM_HEIGHT_DP: Float = 64

struct TopControlBarStateSpec: Equatable {
    var title: String = ""
    var upName: String = ""
    var isFollowing: Bool = false
    var onlineCount: Int = 0
    var batteryPercent: Int = 0
    var isCharging: Bool = false
    var isWifi: Bool = false
    var isFullscreen: Bool = false
    var showPipEntry: Bool = false
}

func resolveTopBarHeightDpSpec(isFullscreen: Bool) -> Float {
    isFullscreen ? TOP_BAR_DEFAULT_HEIGHT_DP : TOP_BAR_DEFAULT_HEIGHT_DP + 8
}

func shouldShowTopBarTitleMarqueeSpec(titleWidthPx: Float, maxWidthPx: Float) -> Bool {
    titleWidthPx > maxWidthPx
}

func resolveTopBarBatteryLevelSpec(level: Int, scale: Int) -> Int {
    guard scale > 0 else { return 0 }
    return min(max(Int(Float(level) / Float(scale) * 100), 0), 100)
}

func isTopBarChargingSpec(status: Int) -> Bool {
    status == 2 || status == 5
}

func shouldShowTopBarBatteryWarningSpec(percent: Int, charging: Bool) -> Bool {
    percent <= 15 && !charging
}

func shouldShowTopBarOnlineCountSpec(count: Int) -> Bool {
    count > 0
}

func shouldShowTopBarFollowButtonSpec(hasUp: Bool) -> Bool {
    hasUp
}

func shouldShowTopBarPipEntrySpec(hasAction: Bool, isFullscreen: Bool) -> Bool {
    hasAction && isFullscreen
}

func resolveTopBarIconSizeDpSpec(isFullscreen: Bool) -> Float {
    isFullscreen ? TOP_BAR_ICON_SIZE_DP : TOP_BAR_ICON_SIZE_DP - 2
}

func resolveTopBarScrimHeightDpSpec() -> Float {
    TOP_BAR_SCRIM_HEIGHT_DP
}

func shouldShowTopBarNetworkHintSpec(isWifi: Bool) -> Bool {
    !isWifi
}

func resolveTopBarFollowLabelSpec(isFollowing: Bool) -> String {
    isFollowing ? "已关注" : "关注"
}

func shouldShowTopBarSoundButtonSpec(hasAudio: Bool) -> Bool {
    hasAudio
}

func shouldUseTopBarGlassSpec(liquidGlassEnabled: Bool) -> Bool {
    liquidGlassEnabled
}

func resolveTopBarTitleMaxWidthDpSpec() -> Float {
    TOP_BAR_TITLE_MAX_WIDTH_DP
}

func shouldInterceptTopBarTouchSpec() -> Bool {
    true
}

func shouldShowTopBarCastButtonSpec(hasCast: Bool) -> Bool {
    hasCast
}

func resolveTopBarLayoutKindSpec(isPortrait: Bool) -> String {
    isPortrait ? "VERTICAL_STACK" : "HORIZONTAL_ROW"
}

func shouldShowTopBarBackButtonSpec() -> Bool {
    true
}

func shouldCollapseTopBarOnFullscreenLockSpec(isScreenLocked: Bool) -> Bool {
    isScreenLocked
}

func shouldUseTopBarShadowTextSpec() -> Bool {
    true
}

func resolveTopBarMenuPlacementSpec(hasAnchor: Bool) -> String {
    hasAnchor ? "ANCHOR" : "FALLBACK"
}

func shouldShowTopBarUploaderAvatarSpec(hasAvatar: Bool) -> Bool {
    hasAvatar
}

func resolveTopBarAnimationKeySpec(title: String) -> String {
    "top_bar_\(title)"
}
func shouldDismissTopBarMenuOnDismissSpec() -> Bool {
    true
}
func shouldShowTopBarQualityLabelSpec(hasQuality: Bool) -> Bool {
    hasQuality
}
func shouldShowTopBarSpeedLabelSpec(speed: Float) -> Bool {
    abs(speed - 1) > 0.01
}
func resolveTopBarPipActionKeySpec() -> String {
    "LocalPlayerPipEntryAction"
}
func shouldNotifyFollowConfirmationSpec() -> Bool {
    true
}
func shouldUseTopBarExactTouchTargetSpec() -> Bool {
    true
}
func shouldHideTopBarWhenLockedSpec(isScreenLocked: Bool) -> Bool {
    isScreenLocked
}
func shouldShowTopBarDanmakuSettingsSpec() -> Bool {
    true
}
func shouldShowTopBarSendDanmakuSpec() -> Bool {
    true
}
func shouldOpenTopBarFavoriteMenuSpec() -> Bool {
    true
}
func resolveTopBarTimeFormatKeySpec() -> String {
    "HH:mm"
}
func shouldRefreshTopBarBatteryPeriodicallySpec() -> Bool {
    true
}
func shouldUseTopBarMarqueeSpec() -> Bool {
    true
}
func shouldShowTopBarMuteIndicatorSpec(muted: Bool) -> Bool {
    muted
}
func shouldShowTopBarBackdropSpec() -> Bool {
    true
}
func shouldTrackTopBarSizeSpec() -> Bool {
    true
}
func resolveTopBarContentPaddingSpec() -> Float {
    12
}
func shouldShowTopBarComposeLayerSpec() -> Bool {
    true
}
func shouldHandleTopBarDragSpec() -> Bool {
    false
}
func resolveTopBarBatteryIconKeySpec(percent: Int, charging: Bool) -> String {
    charging ? "charging" : (percent <= 20 ? "low" : "normal")
}
func shouldResetTopBarMenuOnRotationSpec(rotated: Bool) -> Bool {
    rotated
}
func shouldUseTopBarStateInComposeSpec() -> Bool {
    true
}
func shouldShowTopBarRedDotSpec(hasUpdate: Bool) -> Bool {
    hasUpdate
}
func shouldUseTopBarCompactLayoutSpec(isPortrait: Bool) -> Bool {
    isPortrait
}
func shouldShowTopBarFollowLoadingSpec(isLoading: Bool) -> Bool {
    isLoading
}
func shouldShowTopBarClockSpec() -> Bool {
    true
}
func shouldOpenTopBarLoginOnFollowSpec(isLoggedIn: Bool) -> Bool {
    !isLoggedIn
}
func shouldUseTopBarNoRippleClickSpec() -> Bool {
    true
}
func shouldTrackTopBarCartSpec() -> Bool {
    false
}
func shouldShowTopBarGestureLockSpec() -> Bool {
    true
}
func shouldUseTopBarBatteryReceiverSpec() -> Bool {
    true
}
func shouldRespectTopBarReduceMotionSpec(reduceMotion: Bool) -> Bool {
    reduceMotion
}
func shouldShowTopBarCastingLabelSpec(isCasting: Bool) -> Bool {
    isCasting
}
func shouldOpenTopBarMusicSpec() -> Bool {
    true
}
func shouldShowTopBarOnlineLabelSpec() -> Bool {
    true
}
func shouldKeepTopBarScrimAlphaSpec() -> Float {
    0.45
}
func shouldUseTopBarThemeAdaptiveSpec() -> Bool {
    true
}
func shouldHandleTopBarImmersiveInsetSpec() -> Bool {
    true
}
func shouldShowTopBarMoreMenuSpec() -> Bool {
    true
}
func shouldUseTopBarEmphasisSpec() -> Bool {
    false
}
func shouldShowTopBarLayoutGuideSpec() -> Bool {
    false
}
func shouldCloseTopBarMenuOnBackSpec() -> Bool {
    true
}
func shouldShowTopBarInteractionFeedbackSpec() -> Bool {
    true
}
func shouldHideTopBarInPipSpec() -> Bool {
    true
}
func shouldShowTopBarDanmakuSwitchSpec() -> Bool {
    true
}
func shouldUseTopBarCanvasIconsSpec() -> Bool {
    true
}
func shouldShowTopBarCastIndicatorSpec() -> Bool {
    false
}
func shouldDismissTopBarOnTouchOutsideSpec() -> Bool {
    true
}
func shouldShowTopBarExpandHintSpec() -> Bool {
    false
}
func shouldUseTopBarCompositionLocalThemeSpec() -> Bool {
    true
}
func shouldShowTopBarAccessibilityLabelsSpec() -> Bool {
    true
}
func shouldUseTopBarMenuSourceSpec() -> Bool {
    true
}
func shouldShowTopBarBottomDividerSpec() -> Bool {
    false
}
func shouldUseTopBarBatteryIconVectorSpec() -> Bool {
    true
}
func shouldShowTopBarInlineQualitySpec() -> Bool {
    true
}