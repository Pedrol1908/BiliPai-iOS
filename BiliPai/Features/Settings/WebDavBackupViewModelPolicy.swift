import Foundation

/// 上游 settings/webdav/WebDavBackupViewModel.kt 的 Swift 对照：WebDAV 备份 ViewModel（初始状态默认配置、选中范围为全部作用域、无远端快照、无待本地恢复、非忙碌、无状态文案、恢复不要求重启；配置流 collectLatest 时套用 withConfig 并同步自动备份调度；sameRemote 只比较 baseUrl/remoteDir/username/password，不同则清空远端快照列表；toggleScope 忙碌时忽略且至少保留 1 项；保存配置成功提示 w16a_wd_vm_cfg_saved 并清重启标记；保留份数 0 视为不限制并拼接 w16a_wd_vm_keep_upd_fmt 与 w16a_wd_vm_keep_n_fmt；本地导出/校验/恢复、云端备份/列出/恢复/删除等动作使用 w16a_wd_vm_* 进行中与成功失败文案，取消异常继续抛出，成功失败都清重启标记；清除全部文案方法）。
let WEBDAV_VM_MSG_CFG_SAVED = "w16a_wd_vm_cfg_saved"
let WEBDAV_VM_MSG_KEEP_N_FMT = "w16a_wd_vm_keep_n_fmt"
let WEBDAV_VM_MSG_KEEP_UPD_FMT = "w16a_wd_vm_keep_upd_fmt"
let WEBDAV_VM_MSG_UNLIMITED = "不限制"
let WEBDAV_VM_MSG_EXPORTING_LOCAL = "w16a_wd_vm_exporting_local"
let WEBDAV_VM_MSG_EXPORTED_FMT = "w16a_wd_vm_exported_fmt"
let WEBDAV_VM_MSG_EXPORT_FAIL = "w16a_wd_vm_export_fail"
let WEBDAV_VM_MSG_VERIFYING = "w16a_wd_vm_verifying"
let WEBDAV_VM_MSG_VERIFIED_FMT = "w16a_wd_vm_verified_fmt"
let WEBDAV_VM_MSG_READ_FAIL = "w16a_wd_vm_read_fail"

struct WebDavBackupVmConfigSpec: Equatable {
    var baseUrl: String = ""
    var remoteDir: String = ""
    var username: String = ""
    var password: String = ""
    var maxRemoteBackups: Int = 0
}

struct WebDavBackupUiStateSpec: Equatable {
    var config: WebDavBackupVmConfigSpec = WebDavBackupVmConfigSpec()
    var selectedScopes: [String] = []
    var remoteBackups: [String] = []
    var pendingLocalRestoreKey: String? = nil
    var isBusy: Bool = false
    var statusMessage: String? = nil
    var restoreRequiresRestart: Bool = false
}

func isSameWebDavRemoteSpec(_ a: WebDavBackupVmConfigSpec, _ b: WebDavBackupVmConfigSpec) -> Bool {
    a.baseUrl == b.baseUrl && a.remoteDir == b.remoteDir && a.username == b.username && a.password == b.password
}

func applyWebDavConfigSpec(_ state: WebDavBackupUiStateSpec, next: WebDavBackupVmConfigSpec) -> WebDavBackupUiStateSpec {
    var s = state
    s.config = next
    if !isSameWebDavRemoteSpec(state.config, next) { s.remoteBackups = [] }
    return s
}

func resolveWebDavToggleScopeSpec(selected: [String], scope: String, isBusy: Bool) -> [String] {
    if isBusy { return selected }
    if selected.contains(scope) {
        return selected.count <= 1 ? selected : selected.filter { $0 != scope }
    }
    return selected + [scope]
}

func resolveWebDavRetentionLabelSpec(maxRemoteBackups: Int, formatted: String) -> String {
    maxRemoteBackups <= 0 ? WEBDAV_VM_MSG_UNLIMITED : formatted
}

func resolveWebDavKeepPolicyMessageSpec(maxRemoteBackups: Int, label: String, formatted: String) -> String {
    formatted.replacingOccurrences(of: "%s", with: label)
}

func resolveWebDavActionFailureMessageSpec(errorMessage: String?, fallback: String) -> String {
    let trimmed = (errorMessage ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? fallback : (errorMessage ?? fallback)
}

func resolveWebDavConfigSavedStateSpec(_ state: WebDavBackupUiStateSpec, message: String) -> WebDavBackupUiStateSpec {
    var s = state
    s.statusMessage = message
    s.restoreRequiresRestart = false
    return s
}

func resolveWebDavClearStatusSpec(_ state: WebDavBackupUiStateSpec) -> WebDavBackupUiStateSpec {
    var s = state
    s.statusMessage = nil
    return s
}

func resolveWebDavDismissLocalRestoreSpec(_ state: WebDavBackupUiStateSpec) -> WebDavBackupUiStateSpec {
    var s = state
    s.pendingLocalRestoreKey = nil
    return s
}

func shouldKeepWebDavPendingRestoreOnInspectFailureSpec() -> Bool {
    false
}

func shouldTriggerWebDavAutoBackupSyncOnConfigSpec() -> Bool {
    true
}

func resolveWebDavVerifySuccessMessageSpec(restorableCount: Int, formatted: String) -> String {
    formatted
}

func shouldThrowWebDavCancellationSpec() -> Bool {
    true
}

func resolveWebDavDefaultStateScopesSpec(allScopes: [String]) -> [String] {
    allScopes
}

func resolveWebDavRestartFlagAfterActionSpec() -> Bool {
    false
}