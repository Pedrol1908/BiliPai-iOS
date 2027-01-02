import Foundation

/// 上游 settings/share/SettingsShareScreen.kt 的 Swift 对照：设置分享页（进入记录页面浏览并加载已保存配置；导出用 CreateDocument(application/json) 选择器，选中后记备份动作并导出到 URI；导入用 OpenDocument 选择器，选中后记备份动作并读取导入预览；页面文案键 settings_share_title / common_back / settings_share_chooser_title / settings_share_open_failed / settings_share_import_confirm / settings_share_view_skipped / common_cancel；保存配置弹窗状态与配置名输入本地持有；偏好行为 AppPreference/AppPreferenceGroup 与开关项；状态消息用 AppStatusPill）。
let SETTINGS_SHARE_SCREEN_TITLE_RESOURCE = "settings_share_title"
let SETTINGS_SHARE_SCREEN_BACK_RESOURCE = "common_back"
let SETTINGS_SHARE_CHOOSER_TITLE_RESOURCE = "settings_share_chooser_title"
let SETTINGS_SHARE_OPEN_FAILED_RESOURCE = "settings_share_open_failed"
let SETTINGS_SHARE_IMPORT_CONFIRM_RESOURCE = "settings_share_import_confirm"
let SETTINGS_SHARE_VIEW_SKIPPED_RESOURCE = "settings_share_view_skipped"
let SETTINGS_SHARE_CANCEL_RESOURCE = "common_cancel"
let SETTINGS_SHARE_ANALYTICS_SCREEN = "SettingsShareScreen"
let SETTINGS_SHARE_EXPORT_MIME = "application/json"
let SETTINGS_SHARE_EXPORT_ACTION = "export"
let SETTINGS_SHARE_IMPORT_ACTION = "import"

func shouldHandleSettingsShareExportResultSpec(uriSelected: Bool) -> Bool {
    uriSelected
}

func shouldHandleSettingsShareImportResultSpec(uriSelected: Bool) -> Bool {
    uriSelected
}

func resolveSettingsShareAnalyticsActionSpec(isExport: Bool) -> String {
    isExport ? SETTINGS_SHARE_EXPORT_ACTION : SETTINGS_SHARE_IMPORT_ACTION
}

func resolveSettingsShareLogEventSpec() -> (screen: String, feature: String) {
    (SETTINGS_SHARE_ANALYTICS_SCREEN, "settings_share")
}

func resolveSettingsShareNameDialogDefaultSpec() -> (visible: Bool, name: String) {
    (false, "")
}

func resolveSettingsShareScreenTitleResourceSpec() -> String {
    SETTINGS_SHARE_SCREEN_TITLE_RESOURCE
}

func resolveSettingsShareImportConfirmLabelSpec() -> String {
    SETTINGS_SHARE_IMPORT_CONFIRM_RESOURCE
}

func resolveSettingsShareSkippedViewLabelSpec() -> String {
    SETTINGS_SHARE_VIEW_SKIPPED_RESOURCE
}

func resolveSettingsShareCancelLabelSpec() -> String {
    SETTINGS_SHARE_CANCEL_RESOURCE
}

func resolveSettingsShareOpenFailedLabelSpec() -> String {
    SETTINGS_SHARE_OPEN_FAILED_RESOURCE
}

func shouldLoadSavedProfilesOnEnterSpec() -> Bool {
    true
}

func resolveSettingsShareExportMimeSpec() -> String {
    SETTINGS_SHARE_EXPORT_MIME
}

func resolveSettingsShareBackResourceSpec() -> String {
    SETTINGS_SHARE_SCREEN_BACK_RESOURCE
}

func resolveSettingsShareChooserTitleResourceSpec() -> String {
    SETTINGS_SHARE_CHOOSER_TITLE_RESOURCE
}

func shouldOpenSaveProfileDialogSpec() -> Bool {
    true
}

func shouldDismissSaveProfileDialogOnSuccessSpec(saved: Bool) -> Bool {
    saved
}

func resolveSettingsShareImportLauncherContractsSpec() -> (openDocument: String, createDocument: String) {
    ("OpenDocument", "CreateDocument(application/json)")
}

func resolveSettingsShareStatusFromPendingShareSpec(hasPendingUri: Bool) -> Bool {
    hasPendingUri
}

func resolveSettingsShareEmptyProfilesHintSpec() -> String {
    "saved_profiles_empty"
}