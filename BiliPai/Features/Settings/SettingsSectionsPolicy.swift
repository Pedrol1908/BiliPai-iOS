import Foundation

/// 上游 settings/ui/SettingsSections.kt 的 Swift 对照：设置分区（详情入口模型、57 个根分类动作键与 35 个根分类界面状态字段）。
struct SettingsDetailEntrySpec: Equatable {
    let target: String
    let title: String
    let value: String
    let openFocus: String?
}

struct SettingsRootCategoryStateSpec: Equatable {
    var privacyModeEnabled: Bool
    var searchSuggestionsEnabled: Bool
    var privacyContentAuthenticationEnabled: Bool
    var crashTrackingEnabled: Bool
    var analyticsEnabled: Bool
    var enhancedDiagnosticLoggingEnabled: Bool
    var pluginCount: Int
    var customDownloadPath: String?
    var customImageSavePath: String?
    var cacheSize: String
    var autoCacheClearInterval: String
    var autoCacheClearThresholdGb: Int
    var versionName: String
    var appIcon: String
    var easterEggEnabled: Bool
    var updateStatusText: String
    var isCheckingUpdate: Bool
    var autoCheckUpdateEnabled: Bool
    var appUpdateChannel: String
    var verificationLabel: String
    var verificationSubtitle: String
    var buildSourceValue: String
    var buildSourceSubtitle: String
    var buildFingerprintValue: String
    var buildFingerprintCopyValue: String
    var buildFingerprintSubtitle: String
    var versionClickCount: Int
    var versionClickThreshold: Int
    var feedSources: [String]
    var incrementalTimelineRefreshEnabled: Bool
    var dynamicImagePreviewTextVisible: Bool
    var dynamicCommentPreviewVisible: Bool
    var dynamicDetailImageLayout: String
    var dynamicTopBarCollapseOnScroll: Bool
    var dynamicFeedLayoutMode: String
    var dynamicVisibleTabIds: Set<String>
    var dynamicTabOrder: [String]
}

let SETTINGS_ROOT_CATEGORY_ACTION_KEYS_SPEC: [String] = [
    "onAppearanceClick", "onHomeClick", "onPlaybackClick", "onBottomBarClick", "onPermissionClick",
    "onSpacePrivacyClick", "onLoginActivityClick", "onMessageNotificationClick", "onBlockedListClick", "onCommentFraudHistoryClick",
    "onPluginsClick", "onExportLogsClick", "onSettingsShareClick", "onWebDavBackupClick", "onDownloadPathClick",
    "onImageSavePathClick", "onClearCacheClick", "onAutoCacheClearIntervalChange", "onAutoCacheClearThresholdChange",
    "onGithubClick", "onTelegramClick", "onTelegramGroupClick", "onTwitterClick", "onDonateClick", "onDisclaimerClick",
    "onLicenseClick", "onVerificationClick", "onBuildSourceClick", "onBuildFingerprintClick", "onCheckUpdateClick",
    "onViewReleaseNotesClick", "onVersionClick", "onReplayOnboardingClick", "onTipsClick", "onKeyboardShortcutsClick",
    "onProcessMemoryClick", "onPerformanceHistoryClick", "onOpenLinksClick", "onPrivacyModeChange", "onSearchSuggestionsChange",
    "onPrivacyContentAuthenticationChange", "onCrashTrackingChange", "onAnalyticsChange", "onEnhancedDiagnosticLoggingChange",
    "onEasterEggChange", "onAutoCheckUpdateChange", "onAppUpdateChannelChange", "onFeedSourcesChange",
    "onIncrementalTimelineRefreshChange", "onDynamicImagePreviewTextVisibleChange", "onDynamicCommentPreviewVisibleChange",
    "onDynamicDetailImageLayoutChange", "onDynamicTopBarCollapseOnScrollChange", "onDynamicFeedLayoutModeChange",
    "onDynamicTabVisibilityChange", "onDynamicTabOrderChange"
]