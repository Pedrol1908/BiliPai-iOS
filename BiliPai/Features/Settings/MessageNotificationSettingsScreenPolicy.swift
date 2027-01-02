import Foundation

/// 上游 settings/screen/MessageNotificationSettingsScreen.kt 的 Swift 对照：消息通知设置页（参数 onBack 与 onCustomPushClick；权限请求来源分 主开关启用 MASTER_ENABLE 与 权限行 PERMISSION_ROW；状态流：通知设置取 MessageNotificationSettingsStore.getSettings 默认 MessageNotificationSettings()、自定义推送配置取 PushConfigStore.observeConfig 默认 CustomPushConfig()、实况通知设置取 LiveUpdatePreferences.observeSettings 初值 currentSettings、预览运行标志取 LiveUpdatePreviewController.isRunning；权限检查用 ContextCompat（通知权限在 API33+ 为 POST_NOTIFICATIONS）；生命周期回到前台时重查权限；切换通知总开关前先确认权限；提供自定义推送渠道模式（PushChannelMode）与同步（MessageNotificationSync）、发送器（MessageNotificationNotifier）、多种通知模式（MessageNotificationMode）；各异步保存取消异常直抛并写回设置，失败用 AppStatusPill 提示）。
let MSG_NOTI_PERM_REQUEST_MASTER = "MASTER_ENABLE"
let MSG_NOTI_PERM_REQUEST_ROW = "PERMISSION_ROW"
let MSG_NOTI_DEFAULT_PUSH_CHANNEL_MODE = "DEFAULT"

func shouldRequestNotificationPermissionOnMasterEnableSpec(isEnabling: Bool, hasPermission: Bool) -> Bool {
    isEnabling && !hasPermission
}

func resolveMsgNotiPermissionRequestKindSpec(fromMasterSwitch: Bool) -> String {
    fromMasterSwitch ? MSG_NOTI_PERM_REQUEST_MASTER : MSG_NOTI_PERM_REQUEST_ROW
}

func shouldRecheckMsgNotiPermissionOnResumeSpec(event: String) -> Bool {
    event == "ON_RESUME"
}

func shouldEnableMsgNotiMasterSwitchSpec(hasPermission: Bool) -> Bool {
    true
}

func shouldPersistMsgNotiMasterAfterDeniedSpec() -> Bool {
    false
}

func shouldShowCustomPushEntrySpec(hasHandler: Bool) -> Bool {
    hasHandler
}

func resolveMsgNotiCustomPushModeSpec(_ mode: String?) -> String {
    mode ?? MSG_NOTI_DEFAULT_PUSH_CHANNEL_MODE
}

func shouldShowLiveUpdateSettingsSpec(enabled: Bool) -> Bool {
    enabled
}

func shouldShowLiveUpdatePreviewRunningSpec(isRunning: Bool) -> Bool {
    isRunning
}

func shouldUseMsgNotiSyncSpec(masterEnabled: Bool) -> Bool {
    masterEnabled
}

func shouldStartMsgNotiServiceSpec(masterEnabled: Bool, mode: String) -> Bool {
    masterEnabled && mode != "OFF"
}

func resolveMsgNotiPermissionLabelResourceSpec(granted: Bool) -> String {
    granted ? "permission_status_granted" : "permission_status_not_granted"
}

func shouldOpenSystemNotificationSettingsSpec(permissionRowClick: Bool) -> Bool {
    permissionRowClick
}

func shouldRethrowMsgNotiCancellationSpec() -> Bool {
    true
}

func shouldNotifyMsgNotiSaveFailureSpec(hasError: Bool) -> Bool {
    hasError
}

func resolveMsgNotiDefaultSettingsStateSpec() -> String {
    "MessageNotificationSettings()"
}

func resolveMsgNotiLiveUpdateInitSourceSpec() -> String {
    "LiveUpdatePreferences.currentSettings"
}

func shouldCheckMsgNotiPermissionBeforeSyncSpec() -> Bool {
    true
}

func shouldDisableMsgNotiTogglesWithoutPermissionSpec(hasPermission: Bool) -> Bool {
    false
}

func resolveMsgNotiChannelModeKeysSpec() -> [String] {
    ["DEFAULT", "CUSTOM"]
}

func shouldShowMsgNotiCustomPushSummarySpec(hasCustomConfig: Bool) -> Bool {
    hasCustomConfig
}

func resolveMsgNotiNotificationModeKeysSpec() -> [String] {
    ["OFF", "FOLLOWING", "MESSAGES", "ALL"]
}

func shouldShowMsgNotiPermissionBannerSpec(hasPermission: Bool) -> Bool {
    !hasPermission
}

func shouldUseMsgNotiWorkerSchedulingSpec(masterEnabled: Bool) -> Bool {
    masterEnabled
}

func resolveMsgNotiScreenTitleResourceSpec() -> String {
    "message_notification_settings_title"
}

func shouldShowMsgNotiTestButtonSpec(hasPermission: Bool) -> Bool {
    hasPermission
}

func shouldPreserveMsgNotiSettingsOnPermissionDenySpec() -> Bool {
    true
}

func shouldRefreshMsgNotiLiveUpdateOnSettingsChangeSpec(settingsChanged: Bool) -> Bool {
    settingsChanged
}

func shouldUseMsgNotiSectionDividerSpec(index: Int) -> Bool {
    index > 0
}

func shouldEnableMsgNotiSubTogglesSpec(masterEnabled: Bool) -> Bool {
    masterEnabled
}

func shouldTrackMsgNotiScreenViewSpec() -> Bool {
    true
}
func shouldPersistMsgNotiOnToggleSpec() -> Bool {
    true
}
func shouldClearMsgNotiErrorSpec() -> Bool {
    true
}
func shouldUpdateMsgNotiPermissionStateAfterRequestSpec() -> Bool {
    true
}
func resolveMsgNotiPermissionKeySpec(sdkInt: Int) -> String {
    sdkInt >= 33 ? "POST_NOTIFICATIONS" : "notifications"
}
func shouldShowMsgNotiLiveUpdateSectionSpec(hasController: Bool) -> Bool {
    hasController
}
func shouldStopLiveUpdatePreviewOnDisposeSpec() -> Bool {
    true
}
func shouldShowMsgNotiSyncStatusSpec(hasStatus: Bool) -> Bool {
    hasStatus
}
func shouldUseMsgNotiStatusPillSpec() -> Bool {
    true
}
func shouldRefreshMsgNotiOnForegroundSpec() -> Bool {
    true
}
func shouldSaveMsgNotiSettingsInBackgroundSpec() -> Bool {
    true
}
func shouldRequestMsgNotiPermissionOnRowSpec(hasPermission: Bool) -> Bool {
    !hasPermission
}
func shouldDismissMsgNotiDialogOnGrantedSpec(granted: Bool) -> Bool {
    granted
}
func shouldShowMsgNotiModeOptionsSpec() -> Bool {
    true
}
func shouldUseMsgNotiLauncherContractSpec() -> String {
    "RequestPermission"
}