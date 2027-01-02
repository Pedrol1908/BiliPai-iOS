import Foundation

/// 上游 settings/webdav/WebDavBackupScreen.kt 的 Swift 对照：WebDAV 备份设置页（进入记录页面浏览 WebDavBackupScreen；配置就绪条件为 config.isComplete()；编辑弹层分三模式 SERVER/ACCOUNT/REMOTE_DIR；页面标题 webdav_backup_title、返回 common_back、刷新 common_refresh、保存 common_save、取消 common_cancel；备份作用域取 AppBackupScope 并支持大小与时戳格式化（formatBackupSize/formatBackupTimestamp）；本地导出用 CreateDocument、导入校验用 OpenDocument 选择器；远程备份列表显示云端快照并可恢复/删除；包含二维码图标入口（QrCode2）、恢复确认弹窗、状态消息提示与外部返回键拦截）。
enum WebDavEditModeSpec: String {
    case server = "SERVER"
    case account = "ACCOUNT"
    case remoteDir = "REMOTE_DIR"
}

let WEBDAV_SCREEN_TITLE_RESOURCE = "webdav_backup_title"
let WEBDAV_SCREEN_BACK_RESOURCE = "common_back"
let WEBDAV_SCREEN_REFRESH_RESOURCE = "common_refresh"
let WEBDAV_SCREEN_SAVE_RESOURCE = "common_save"
let WEBDAV_SCREEN_CANCEL_RESOURCE = "common_cancel"
let WEBDAV_SCREEN_ANALYTICS_NAME = "WebDavBackupScreen"

func shouldEnableWebDavScreenReadySpec(isComplete: Bool) -> Bool {
    isComplete
}

func resolveWebDavEditModeKeysSpec() -> [String] {
    ["SERVER", "ACCOUNT", "REMOTE_DIR"]
}

func resolveWebDavScreenTitleResourceSpec() -> String {
    WEBDAV_SCREEN_TITLE_RESOURCE
}

func resolveWebDavScreenSaveLabelResourceSpec() -> String {
    WEBDAV_SCREEN_SAVE_RESOURCE
}

func resolveWebDavScreenCancelLabelResourceSpec() -> String {
    WEBDAV_SCREEN_CANCEL_RESOURCE
}

func resolveWebDavScreenRefreshLabelResourceSpec() -> String {
    WEBDAV_SCREEN_REFRESH_RESOURCE
}

func shouldShowWebDavEditDialogSpec(requested: Bool) -> Bool {
    requested
}

func shouldEnableWebDavBackupNowSpec(ready: Bool, isBusy: Bool) -> Bool {
    ready && !isBusy
}

func resolveWebDavScreenAnalyticsNameSpec() -> String {
    WEBDAV_SCREEN_ANALYTICS_NAME
}

func shouldShowWebDavRestoreConfirmSpec(hasPendingEntry: Bool) -> Bool {
    hasPendingEntry
}

func resolveWebDavScreenEditModeTitleResourceSpec(mode: String) -> String {
    switch mode {
    case "ACCOUNT": return "webdav_account"
    case "REMOTE_DIR": return "webdav_remote_dir"
    default: return "webdav_server"
    }
}

func shouldUseWebDavQrEntrySpec(hasQrHandler: Bool) -> Bool {
    hasQrHandler
}

func resolveWebDavRemoteEntryCountSpec(count: Int) -> Int {
    max(count, 0)
}

func shouldShowWebDavEmptyRemoteSpec(count: Int, isBusy: Bool) -> Bool {
    count == 0 && !isBusy
}

func shouldDisableWebDavActionsWhileBusySpec(isBusy: Bool) -> Bool {
    isBusy
}

func resolveWebDavScopeToggleGateSpec(isBusy: Bool, selectedCount: Int) -> Bool {
    !isBusy && selectedCount > 1
}

func shouldKeepWebDavDialogOnFailureSpec(saveSucceeded: Bool) -> Bool {
    !saveSucceeded
}

func resolveWebDavScreenBottomInsetSpec(navigationBarsBottom: Float) -> Float {
    navigationBarsBottom
}

func shouldClearWebDavStatusOnEditSpec() -> Bool {
    true
}

func shouldRequestWebDavTestConnectionSpec(ready: Bool, isBusy: Bool) -> Bool {
    ready && !isBusy
}

func shouldOpenWebDavLocalExportSpec() -> Bool {
    true
}

func shouldOpenWebDavLocalImportSpec() -> Bool {
    true
}

func resolveWebDavScreenSectionTitleKindSpec(kind: String) -> String {
    kind == "remote" ? "remoteList" : "local"
}

func shouldShowWebDavRetryListSpec(hasError: Bool, count: Int) -> Bool {
    hasError && count == 0
}

func shouldKeepWebDavConfigDraftSpec(hasUnsavedChanges: Bool) -> Bool {
    hasUnsavedChanges
}

func shouldUseWebDavScreenScrollHostExternalSpec() -> Bool {
    true
}

func shouldPersistWebDavConfigOnSaveSpec(valid: Bool) -> Bool {
    valid
}

func shouldDismissWebDavEditDialogOnSaveSpec(succeeded: Bool) -> Bool {
    succeeded
}

func shouldUseWebDavStatusPillSpec() -> Bool {
    true
}

func resolveWebDavScreenListKeySpec(prefix: String, id: String) -> String {
    "\(prefix):\(id)"
}

func shouldBlockWebDavNavigationWhileBusySpec(isBusy: Bool) -> Bool {
    isBusy
}

func shouldRefreshWebDavListAfterRestoreSpec(restored: Bool) -> Bool {
    restored
}

func shouldRefreshWebDavListAfterDeleteSpec(deleted: Bool) -> Bool {
    deleted
}

func shouldRefreshWebDavListAfterBackupSpec(backedUp: Bool) -> Bool {
    backedUp
}

func resolveWebDavScreenModeBadgeSpec(ready: Bool) -> String {
    ready ? "ready" : "incomplete"
}

func shouldShowWebDavAdvancedFieldSpec(mode: String) -> Bool {
    mode == "REMOTE_DIR"
}

func shouldRequireWebDavRestartAfterRestoreSpec(requiresRestart: Bool) -> Bool {
    requiresRestart
}

func shouldPreserveWebDavScrollOnUpdateSpec() -> Bool {
    true
}

func shouldMarkWebDavScreenEditedSpec(draftChanged: Bool) -> Bool {
    draftChanged
}