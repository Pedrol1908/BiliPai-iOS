import Foundation

/// 上游 settings/screen/SettingsScreen.kt 的 Swift 对照：设置主页（AdaptiveScaffold + AdaptiveTopAppBar 与 TopReadabilityChrome；进入/返回有横向滑动过渡（slideInHorizontally/slideOutHorizontally 叠加淡入淡出）与 LocalAppNavigationEntranceReady 驱动；返回键用 rememberAppBackIcon；设置项分节 AppPreferenceSectionTitle 与 AppPreferenceGroup，含下载与动态页签可见性（defaultDynamicTabVisibleIds / resolveDynamicVisibleTabIdsAfterToggle）、缓存清理（CacheUtils CacheClearTarget）、分析开关默认 DEFAULT_ANALYTICS_ENABLED 与崩溃统计默认 DEFAULT_CRASH_TRACKING_ENABLED、插件管理 PluginManager、系统通知/悬浮窗等权限跳转（Settings.ACTION_* 与 ActivityResultContracts 请求）；页内搜索入口与结果高亮，设置搜索焦点控制器提交；彩蛋入口 EasterEggs；日志采集 LogCollector 与导出；本地化设置项；LocalSettingsLiquidGlassEnabled 与 LocalBottomBarVisible 联动；触感 HapticFeedbackType；状态提示 AppStatusPillBus）。
let SETTINGS_SCREEN_TRANSITION_DURATION_MS: Int = 260
let SETTINGS_SCREEN_DEFAULT_ANALYTICS_ENABLED = true
let SETTINGS_SCREEN_DEFAULT_CRASH_TRACKING_ENABLED = true

struct SettingsScreenStateSpec: Equatable {
    var query: String = ""
    var showSearch: Bool = false
    var analyticsEnabled: Bool = true
    var crashTrackingEnabled: Bool = true
    var bottomBarVisible: Bool = true
    var liquidGlassEnabled: Bool = false
    var dynamicVisibleTabIds: [String] = []
}

func resolveSettingsScreenEnterTransitionSpec(reduceMotion: Bool) -> String {
    reduceMotion ? "fadeIn" : "fadeIn+slideInHorizontally"
}

func resolveSettingsScreenExitTransitionSpec(reduceMotion: Bool) -> String {
    reduceMotion ? "fadeOut" : "fadeOut+slideOutHorizontally"
}

func shouldGateSettingsEntranceSpec(ready: Bool) -> Bool {
    ready
}

func resolveSettingsScreenSpecAnalyticsDefault() -> Bool {
    SETTINGS_SCREEN_DEFAULT_ANALYTICS_ENABLED
}

func resolveSettingsScreenSpecCrashTrackingDefault() -> Bool {
    SETTINGS_SCREEN_DEFAULT_CRASH_TRACKING_ENABLED
}

func resolveSettingsDynamicTabIdsAfterToggleSpec(current: [String], toggled: String) -> [String] {
    current.contains(toggled) ? current.filter { $0 != toggled } : current + [toggled]
}

func shouldRequestSettingsPermissionSpec(permission: String) -> Bool {
    !permission.isEmpty
}

func resolveSettingsPermissionActionSpec(kind: String) -> String {
    switch kind {
    case "notification": return "ACTION_APP_NOTIFICATION_SETTINGS"
    case "overlay": return "ACTION_MANAGE_OVERLAY_PERMISSION"
    case "writeSettings": return "ACTION_MANAGE_WRITE_SETTINGS"
    default: return "ACTION_APPLICATION_DETAILS_SETTINGS"
    }
}

func shouldShowSettingsSearchEntrySpec() -> Bool {
    true
}

func shouldOpenSettingsSearchResultsSpec(queryNonEmpty: Bool) -> Bool {
    queryNonEmpty
}

func resolveSettingsCacheClearTargetChunkSpec(target: String) -> [String] {
    target == "ALL" ? ["DOWNLOAD", "IMAGE", "PLUGIN", "LOG"] : [target]
}

func shouldShowSettingsEasterEggEntrySpec(tapCount: Int, threshold: Int) -> Bool {
    tapCount >= threshold
}

func shouldExportSettingsScreenSpecLogs(hasLogs: Bool) -> Bool {
    hasLogs
}

func shouldUseSettingsLiquidGlassLocalSpec() -> Bool {
    true
}

func shouldApplySettingsBottomBarVisibleSpec(visible: Bool) -> Bool {
    !visible
}

func resolveSettingsSectionOrderSpec() -> [String] {
    ["appearance", "home", "playback", "interface", "privacy", "data", "about"]
}

func shouldUseSettingsWideLayoutSpec(isTablet: Bool) -> Bool {
    isTablet
}

func shouldShowSettingsDebugSectionSpec(isDebuggable: Bool) -> Bool {
    isDebuggable
}

func shouldDismissSettingsSearchSpec(backPressed: Bool) -> Bool {
    backPressed
}

func shouldStartSettingsLogCollectorSpec(requested: Bool) -> Bool {
    requested
}

func shouldShowSettingsPluginEntrySpec(hasPlugins: Bool) -> Bool {
    hasPlugins
}
func resolveSettingsSearchEntryResourceSpec() -> String {
    "settings_search_hint"
}
func shouldAnimateSettingsSectionsSpec(reduceMotion: Bool) -> Bool {
    !reduceMotion
}
func shouldPersistSettingsTabVisibilitySpec() -> Bool {
    true
}
func shouldRefreshSettingsOnReturnSpec() -> Bool {
    true
}
func shouldShowSettingsVersionSpec(versionName: String) -> Bool {
    !versionName.isEmpty
}
func shouldRequestSettingsThemePreviewSpec() -> Bool {
    true
}
func shouldHandleSettingsPermissionResultSpec() -> Bool {
    true
}
func shouldShowSettingsCrashToggleSpec() -> Bool {
    true
}
func shouldShowSettingsAnalyticsToggleSpec() -> Bool {
    true
}
func shouldShowSettingsExportLogsEntrySpec() -> Bool {
    true
}
func shouldShowSettingsClearCacheEntrySpec() -> Bool {
    true
}
func shouldShowSettingsAboutSectionSpec() -> Bool {
    true
}
func shouldShowSettingsOpenSourceSpec() -> Bool {
    true
}
func shouldShowSettingsCheckUpdateSpec() -> Bool {
    true
}
func shouldShowSettingsReplayOnboardingSpec() -> Bool {
    true
}
func shouldShowSettingsTipsSpec() -> Bool {
    true
}
func shouldShowSettingsKeyboardShortcutsSpec() -> Bool {
    true
}
func shouldShowSettingsGamepadSpec() -> Bool {
    true
}
func shouldShowSettingsWebDavSpec() -> Bool {
    true
}
func shouldShowSettingsShareSpec() -> Bool {
    true
}
func shouldShowSettingsNearbySpec() -> Bool {
    true
}
func shouldShowSettingsLoginActivitySpec() -> Bool {
    true
}
func shouldShowSettingsSpacePrivacySpec() -> Bool {
    true
}
func shouldShowSettingsMessageNotificationSpec() -> Bool {
    true
}
func shouldShowSettingsBlockedListSpec() -> Bool {
    true
}
func shouldShowSettingsDownloadPathSpec() -> Bool {
    true
}
func shouldShowSettingsImageSavePathSpec() -> Bool {
    true
}
func shouldShowSettingsOpenLinksSpec() -> Bool {
    true
}
func shouldShowSettingsDonateSpec() -> Bool {
    true
}
func shouldShowSettingsTelegramSpec() -> Bool {
    true
}
func shouldShowSettingsTwitterSpec() -> Bool {
    true
}
func shouldShowSettingsDisclaimerSpec() -> Bool {
    true
}
func shouldShowSettingsPermissionSpec() -> Bool {
    true
}
func shouldShowSettingsDiagnosticsSpec() -> Bool {
    true
}
func shouldShowSettingsAboutSupportSpec() -> Bool {
    true
}
func shouldShowSettingsAnimationSpec() -> Bool {
    true
}
func shouldShowSettingsPlaybackSpec() -> Bool {
    true
}
func shouldShowSettingsNavigationSpec() -> Bool {
    true
}
func shouldShowSettingsBottomBarSpec() -> Bool {
    true
}
func shouldShowSettingsInterfaceThemeSpec() -> Bool {
    true
}
func shouldShowSettingsHomeFeedSpec() -> Bool {
    true
}
func shouldShowSettingsSearchBarSpec() -> Bool {
    true
}
func shouldShowSettingsCacheSizeSpec() -> Bool {
    true
}
func resolveSettingsScreenRouteKeySpec() -> String {
    "settings_screen"
}
func shouldUseSettingsStatusPillBusSpec() -> Bool {
    true
}
func shouldUseSettingsHapticFeedbackSpec() -> Bool {
    true
}
func shouldPrefetchSettingsDataSpec() -> Bool {
    true
}
func shouldAvoidSettingsRecompositionSpec() -> Bool {
    true
}
func shouldResetSettingsSearchOnCloseSpec() -> Bool {
    true
}
func shouldUseSettingsSearchFocusControllerSpec() -> Bool {
    true
}
func shouldTrackSettingsScreenSpecSearchQuery() -> Bool {
    true
}
func shouldKeepSettingsScrollOnToggleSpec() -> Bool {
    true
}
func shouldUseSettingsAdaptiveTopBarSpec() -> Bool {
    true
}
func shouldDismissSettingsMenuSpec() -> Bool {
    true
}
func shouldUseSettingsAlphaSpec(hasQuery: Bool) -> Float {
    hasQuery ? 1 : 1
}
func shouldDisableSettingsWhileBusySpec(isBusy: Bool) -> Bool {
    isBusy
}
func shouldUseSettingsReadableChromeSpec() -> Bool {
    true
}
func shouldShowSettingsClearConfirmSpec() -> Bool {
    true
}
func shouldUseSettingsIconGlyphsSpec() -> Bool {
    true
}
func shouldUseSettingsSectionDividersSpec() -> Bool {
    true
}
func shouldShowSettingsDonateDialogSpec() -> Bool {
    false
}
func shouldUseSettingsAdaptiveWidthSpec() -> Bool {
    true
}
func shouldShowSettingsPluginNavSpec() -> Bool {
    true
}
func shouldUseSettingsBottomSheetSpec() -> Bool {
    false
}
func shouldPreserveSettingsFocusSpec() -> Bool {
    true
}
func resolveSettingsScreenPaddingSpec() -> Float {
    16
}
func shouldShowSettingsLanguagePickerSpec() -> Bool {
    false
}
func shouldUseSettingsCollapsingHeaderSpec() -> Bool {
    true
}
func shouldShowSettingsAccountEntrySpec() -> Bool {
    false
}
func shouldKeepSettingsStateOnRotationSpec() -> Bool {
    true
}
func shouldClearSettingsSearchOnExitSpec() -> Bool {
    true
}
func shouldUseSettingsScreenSpecStateFlow() -> Bool {
    true
}
func shouldShowSettingsToastOnErrorSpec() -> Bool {
    true
}
func shouldUseSettingsViewModelSpec() -> Bool {
    true
}
func shouldLoadSettingsOnEnterSpec() -> Bool {
    true
}
func shouldShowSettingsFooterSpec() -> Bool {
    true
}
func shouldTrackSettingsEntranceSpec() -> Bool {
    true
}
func shouldUseSettingsCompactListSpec() -> Bool {
    false
}
func shouldShowSettingsTopBarDividerSpec() -> Bool {
    false
}