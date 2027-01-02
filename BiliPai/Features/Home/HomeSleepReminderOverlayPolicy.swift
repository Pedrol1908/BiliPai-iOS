import Foundation

/// 上游 home/HomeSleepReminderOverlay.kt 的 Swift 对照：首页深夜睡眠提醒宿主（HomeSleepReminderHost 接收 visibleInChrome、listTopPadding、isLiquidGlassEnabled、isHeaderBlurEnabled 等参数；浮条与设置弹窗状态各自局限在独立组合范围；使用 AppAlertDialog 设置弹窗（开关项），浮条支持点击打开设置、关闭；支持 AppThemeMode 与暗色判定、AppSurfaceTokens 与 AppShapes 容器形状、液态玻璃/统一模糊背景、AppFilterChip、窗宽 2:1 的 MediaQuery 复刻与 imePadding/safeDrawing 内边距；减动效或组件动效关闭时降级过渡；提醒发出后由本机延迟计时收起并写回设置）。
let HOME_SLEEP_REMINDER_BANNER_MAX_WIDTH_DP: Float = 460
let HOME_SLEEP_REMINDER_ETA_HEIGHT_DP: Float = 16
let HOME_SLEEP_REMINDER_SECONDS_MS: Int64 = 1000

struct HomeSleepReminderHostSpec: Equatable {
    var visibleInChrome: Bool = false
    var listTopPaddingDp: Float = 0
    var isLiquidGlassEnabled: Bool = false
    var isHeaderBlurEnabled: Bool = false
}

func shouldShowSleepReminderBannerSpec(visibleInChrome: Bool, withinSleepWindow: Bool, dismissed: Bool) -> Bool {
    visibleInChrome && withinSleepWindow && !dismissed
}

func shouldShowSleepReminderSettingsDialogSpec(dialogRequested: Bool) -> Bool {
    dialogRequested
}

func resolveSleepReminderBannerMaxWidthDpSpec() -> Float {
    HOME_SLEEP_REMINDER_BANNER_MAX_WIDTH_DP
}

func shouldReduceSleepReminderMotionSpec(systemReduceMotion: Bool, componentMotionEnabled: Bool) -> Bool {
    systemReduceMotion || !componentMotionEnabled
}

func resolveSleepReminderEnterTransitionSpec(reduceMotion: Bool) -> String {
    reduceMotion ? "fadeIn" : "fadeIn+slideInVertically"
}

func resolveSleepReminderExitTransitionSpec(reduceMotion: Bool) -> String {
    reduceMotion ? "fadeOut" : "fadeOut+slideOutVertically"
}

func resolveSleepReminderDialogMaxHeightDpSpec(screenHeightDp: Float) -> Float {
    screenHeightDp * 0.8
}

func shouldDismissSleepReminderAfterTimeoutSpec(delayElapsed: Bool) -> Bool {
    delayElapsed
}

func shouldRecheckSleepReminderOnResumeSpec(resumed: Bool) -> Bool {
    resumed
}

func resolveSleepReminderDialogTitleResourceSpec() -> String {
    "w16a_sleep_reminder_title"
}

func resolveSleepReminderGlassBackgroundSpec(liquidGlassEnabled: Bool, headerBlurEnabled: Bool) -> String {
    if liquidGlassEnabled { return "liquidGlass" }
    return headerBlurEnabled ? "haze" : "surface"
}

func shouldUseSleepReminderDarkVariantSpec(isAppInDarkTheme: Bool) -> Bool {
    isAppInDarkTheme
}

func shouldDismissSleepReminderOnOutsideTapSpec() -> Bool {
    true
}

func resolveSleepReminderSnackbarDurationSpec() -> Int {
    4000
}

func shouldPersistSleepReminderDismissSpec(dismissed: Bool) -> Bool {
    dismissed
}

func resolveSleepReminderFabOffsetSpec(listTopPaddingDp: Float) -> Float {
    max(listTopPaddingDp, 0)
}

func shouldShowSleepReminderSwitchSpec(currentEnabled: Bool) -> Bool {
    currentEnabled
}

func shouldResetSleepReminderStateOnDisposeSpec() -> Bool {
    true
}

func resolveSleepReminderOverlayZIndexSpec(isShowing: Bool) -> Float {
    isShowing ? 1 : 0
}

func shouldBlockSleepReminderDuringImeSpec(imeOpen: Bool) -> Bool {
    imeOpen
}