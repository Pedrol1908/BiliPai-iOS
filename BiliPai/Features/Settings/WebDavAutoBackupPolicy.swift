import Foundation

/// 上游 settings/webdav/WebDavAutoBackupWorker.kt 的 Swift 对照：WebDAV 自动备份跳过/成功/IO 重试/其他失败结果与唯一任务名、网络约束。
let WEBDAV_AUTO_BACKUP_UNIQUE_WORK_NAME = "webdav_auto_backup"
let WEBDAV_AUTO_BACKUP_TAG = "webdav_auto_backup"

enum WebDavAutoBackupOutcome: String, Equatable {
    case skipped = "SKIPPED"
    case success = "SUCCESS"
    case retry = "RETRY"
    case failure = "FAILURE"
}

struct WebDavAutoBackupConstraints: Equatable {
    var requiresNetworkConnected: Bool = true
}

func resolveWebDavAutoBackupOutcome(shouldSchedule: Bool, backupSucceeded: Bool, isIoError: Bool) -> WebDavAutoBackupOutcome {
    if !shouldSchedule { return .skipped }
    if backupSucceeded { return .success }
    return isIoError ? .retry : .failure
}

func resolveWebDavAutoBackupConstraints() -> WebDavAutoBackupConstraints { WebDavAutoBackupConstraints() }

/// 配置不满足自动备份条件时取消已排程的唯一任务。
func shouldCancelWebDavAutoBackupWhenUnconfigured(shouldSchedule: Bool) -> Bool { !shouldSchedule }