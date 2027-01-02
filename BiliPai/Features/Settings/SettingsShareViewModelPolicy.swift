import Foundation

/// 上游 settings/share/SettingsShareViewModel.kt 的 Swift 对照：设置分享 ViewModel（初始状态 isBusy=false、statusMessage=nil、无待导入会话、无待分享 URI、includeDeviceDebug 默认 true、空闲配置列表；runAction 在忙碌时直接返回、进入时写 loading 文案、取消异常继续抛出、其它异常回退 fallbackError、finally 复位忙碌；保存/覆盖/删除/恢复/导出/生成分享/读取导入/应用导入 15 组资源键与文案、覆盖与新增配置列表排序（导出的时间倒序）、consumeShareUri 仅在期望为空或相等时清空、confirmImport 无会话直接返回、导入结果按跳过数选择合并文案）。
struct SettingsShareUiStateSpec: Equatable {
    var isBusy: Bool = false
    var statusMessage: String? = nil
    var pendingImportSessionKey: String? = nil
    var pendingShareUri: String? = nil
    var includeDeviceDebug: Bool = true
    var savedProfiles: [String] = []
}

struct SavedSettingsProfileSpec: Equatable {
    let fileName: String
    let name: String
    let exportedAtIso: String
}

func shouldStartSettingsShareActionSpec(isBusy: Bool) -> Bool {
    !isBusy
}

func resolveSettingsShareActionErrorSpec(errorMessage: String?, fallback: String) -> String {
    let trimmed = (errorMessage ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? fallback : (errorMessage ?? fallback)
}

func resolveSettingsShareStartStateSpec(_ state: SettingsShareUiStateSpec, loadingMessage: String) -> SettingsShareUiStateSpec {
    var next = state
    next.isBusy = true
    next.statusMessage = loadingMessage
    return next
}

func resolveSettingsShareFinishStateSpec(_ state: SettingsShareUiStateSpec) -> SettingsShareUiStateSpec {
    var next = state
    next.isBusy = false
    return next
}

func resolveSettingsShareSaveStatusKeySpec(isOverwrite: Bool) -> String {
    isOverwrite ? "w20_shr_overwritten_fmt" : "w16a_shr_saved_fmt"
}

func mergeSavedProfilesSpec(existing: [SavedSettingsProfileSpec], profile: SavedSettingsProfileSpec) -> [String] {
    var names = existing.map { $0.fileName }.filter { $0 != profile.fileName }
    names.insert(profile.fileName, at: 0)
    let exported = existing.filter { $0.fileName != profile.fileName } + [profile]
    return exported.sorted { $0.exportedAtIso > $1.exportedAtIso }.map { $0.fileName }
}

func removeSavedProfileSpec(existing: [String], fileName: String) -> [String] {
    existing.filter { $0 != fileName }
}

func shouldClearPendingShareUriSpec(expectedUri: String?, pendingShareUri: String?) -> Bool {
    expectedUri == nil || expectedUri == pendingShareUri
}

func resolveImportStatusResourceSpec(skippedCount: Int) -> String {
    skippedCount > 0 ? "w16a_shr_imp_skip_fmt" : "w16a_shr_imp_cnt_fmt"
}

func resolveImportStatusTextSpec(appliedCount: Int, skippedCount: Int) -> String {
    skippedCount > 0
        ? "已导入 \(appliedCount) 项设置，已跳过 \(skippedCount) 项"
        : "已导入 \(appliedCount) 项设置"
}

func resolveSettingsShareExportStatusResourceSpec(includeDeviceDebug: Bool) -> String {
    includeDeviceDebug ? "w16a_shr_exported_dbg" : "w16a_shr_exported"
}

func resolveSettingsShareGenerateStatusResourceSpec(includeDeviceDebug: Bool) -> String {
    includeDeviceDebug ? "w16a_shr_shared_dbg" : "w16a_shr_shared"
}

let SETTINGS_SHARE_ACTION_KEYS: [String: String] = [
    "saveLoading": "w16a_shr_saving",
    "saveFallback": "w16a_shr_save_fail",
    "deleteLoading": "w20_shr_deleting",
    "deleteFallback": "w20_shr_del_fail",
    "restoreLoading": "w16a_shr_restoring",
    "restoreFallback": "w16a_shr_rest_fail",
    "exportLoading": "w16a_shr_exporting",
    "exportFallback": "vp_ov_export_failed",
    "shareLoading": "w16a_shr_sharing",
    "shareFallback": "w16a_shr_share_fail",
    "readLoading": "w16a_shr_reading",
    "readFallback": "w16a_shr_read_fail",
    "applyLoading": "w16a_shr_applying",
    "applyFallback": "w16a_shr_import_fail"
]

func shouldConfirmImportSpec(hasPendingSession: Bool) -> Bool {
    hasPendingSession
}

func resolveSettingsShareLoadImportSuccessStateSpec(_ state: SettingsShareUiStateSpec, sessionKey: String) -> SettingsShareUiStateSpec {
    var next = state
    next.pendingImportSessionKey = sessionKey
    next.statusMessage = nil
    return next
}

func resolveSettingsShareLoadImportFailureStateSpec(_ state: SettingsShareUiStateSpec, message: String) -> SettingsShareUiStateSpec {
    var next = state
    next.pendingImportSessionKey = nil
    next.statusMessage = message
    return next
}