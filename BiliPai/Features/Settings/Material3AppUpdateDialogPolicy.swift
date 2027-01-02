import Foundation

/// 上游 settings/update/Material3AppUpdateDialog.kt 的 Swift 对照：Material3 应用更新弹窗（版本与更新日志、下载进度、安装按钮可用性、关闭与失败重试）。
struct Material3AppUpdateDialogSpec: Equatable {
    var visible: Bool
    var versionName: String
    var releaseNotes: String
    var downloadProgress: Float
    var isDownloading: Bool
    var canInstall: Bool
    var canRetry: Bool
    var errorMessage: String?
}

func resolveMaterial3AppUpdateDialogSpec(visible: Bool, versionName: String, releaseNotes: String, downloadProgress: Float, isDownloading: Bool, downloadedBytes: Int64, totalBytes: Int64, errorMessage: String?) -> Material3AppUpdateDialogSpec {
    let trimmed = errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let ready = totalBytes > 0 && downloadedBytes >= totalBytes && trimmed.isEmpty
    return Material3AppUpdateDialogSpec(visible: visible, versionName: versionName, releaseNotes: releaseNotes, downloadProgress: min(max(downloadProgress, 0), 1), isDownloading: isDownloading, canInstall: ready && !isDownloading, canRetry: !trimmed.isEmpty, errorMessage: trimmed.isEmpty ? nil : trimmed)
}

func shouldShowMaterial3UpdateDialogForce(forceUpdate: Bool) -> Bool { forceUpdate }