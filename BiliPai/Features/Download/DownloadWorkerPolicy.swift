import Foundation

/// 上游 download/DownloadWorker.kt 的 Swift 对照：后台下载 Worker（任务 ID 入参、video_download 标签、按任务分配的通知 ID、IO/超时重试与其他失败）。
let DOWNLOAD_WORKER_KEY_TASK_ID = "task_id"
let DOWNLOAD_WORKER_TAG = "video_download"

struct DownloadWorkerSpec: Equatable {
    var taskId: String
    var hasValidTask: Bool
    var notificationId: Int
    var tag: String = DOWNLOAD_WORKER_TAG
    var scheduleRetry: Bool
    var outcome: String
}

func resolveDownloadWorkerSpec(taskId: String, taskExists: Bool, failed: Bool, isIoOrTimeout: Bool, notificationId: Int) -> DownloadWorkerSpec {
    if taskId.isEmpty || !taskExists {
        return DownloadWorkerSpec(taskId: taskId, hasValidTask: false, notificationId: notificationId, scheduleRetry: false, outcome: "FAILURE")
    }
    if !failed { return DownloadWorkerSpec(taskId: taskId, hasValidTask: true, notificationId: notificationId, scheduleRetry: false, outcome: "SUCCESS") }
    return DownloadWorkerSpec(taskId: taskId, hasValidTask: true, notificationId: notificationId, scheduleRetry: isIoOrTimeout, outcome: isIoOrTimeout ? "RETRY" : "FAILURE")
}

func resolveDownloadWorkerNotificationId(base: Int, taskHash: Int) -> Int { base + (abs(taskHash) % 1000) }