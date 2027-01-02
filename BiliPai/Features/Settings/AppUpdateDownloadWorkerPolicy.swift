import Foundation

/// 上游 settings/update/AppUpdateDownloadWorker.kt 的 Swift 对照：应用更新下载 Worker（唯一任务名、联网约束、退避重试、前台进度与取消停止）。
let APP_UPDATE_DOWNLOAD_WORK_NAME = "app_update_download"
let APP_UPDATE_DOWNLOAD_TAG = "app_update"

struct AppUpdateDownloadWorkerSpec: Equatable {
    var workName: String = APP_UPDATE_DOWNLOAD_WORK_NAME
    var tag: String = APP_UPDATE_DOWNLOAD_TAG
    var requiresNetwork: Bool = true
    var backoffSeconds: Int64 = 30
    var progress: Float
    var outcome: String
    var cancelsOnStop: Bool = true
}

func resolveAppUpdateDownloadWorkerSpec(url: String, failed: Bool, isIoError: Bool, progress: Float) -> AppUpdateDownloadWorkerSpec {
    if url.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
        return AppUpdateDownloadWorkerSpec(progress: 0, outcome: "FAILURE")
    }
    if !failed { return AppUpdateDownloadWorkerSpec(progress: min(max(progress, 0), 1), outcome: "SUCCESS") }
    return AppUpdateDownloadWorkerSpec(progress: min(max(progress, 0), 1), outcome: isIoError ? "RETRY" : "FAILURE")
}

func resolveAppUpdateDownloadBackoffSeconds(attempt: Int) -> Int64 {
    min(Int64(max(attempt, 1)) * 30, 300)
}