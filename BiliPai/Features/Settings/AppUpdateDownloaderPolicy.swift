import Foundation

/// 上游 settings/update/AppUpdateDownloader.kt 的 Swift 对照：APK 更新下载缓存目录、URL/文件名校验、超时参数、进度与结果状态。
let APP_UPDATE_DOWNLOAD_CONNECT_TIMEOUT_MS: Int64 = 10_000
let APP_UPDATE_DOWNLOAD_READ_TIMEOUT_MS: Int64 = 30_000

func resolveAppUpdateCacheDir(cacheDirectory: URL) -> URL {
    cacheDirectory.appendingPathComponent("app_update", isDirectory: true)
}

func sanitizeAppUpdateFileName(_ raw: String) -> String {
    let fallback = "BiliPai-update.apk"
    let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.isEmpty { return fallback }
    let forbidden = CharacterSet(charactersIn: "/\\:*?\"<>|\u{0}")
    var safe = trimmed.components(separatedBy: forbidden).joined(separator: "_")
    safe = safe.replacingOccurrences(of: "..", with: "_")
    if safe.isEmpty || safe == "." || safe == ".." { return fallback }
    if !safe.lowercased().hasSuffix(".apk") { safe += ".apk" }
    return safe
}

func isValidAppUpdateDownloadUrl(_ raw: String) -> Bool {
    guard let url = URL(string: raw.trimmingCharacters(in: .whitespacesAndNewlines)), let scheme = url.scheme?.lowercased() else { return false }
    return (scheme == "https" || scheme == "http") && url.host?.isEmpty == false
}

struct AppUpdateDownloaderDownloadState: Equatable {
    var totalBytes: Int64
    var downloadedBytes: Int64 = 0
    var isComplete: Bool = false
    var error: String? = nil

    var progress: Float {
        guard totalBytes > 0 else { return 0 }
        return min(max(Float(downloadedBytes) / Float(totalBytes), 0), 1)
    }
}

func startAppUpdateDownload(totalBytes: Int64) -> AppUpdateDownloaderDownloadState {
    AppUpdateDownloaderDownloadState(totalBytes: max(totalBytes, 0))
}

func updateAppUpdateDownloadProgress(current: AppUpdateDownloaderDownloadState, downloadedBytes: Int64, totalBytesFromResponse: Int64? = nil) -> AppUpdateDownloaderDownloadState {
    var copy = current
    if let total = totalBytesFromResponse, total > 0 { copy.totalBytes = total }
    copy.downloadedBytes = max(downloadedBytes, 0)
    copy.isComplete = copy.totalBytes > 0 && copy.downloadedBytes >= copy.totalBytes
    return copy
}

func isAppUpdateHttpStatusAcceptable(_ statusCode: Int) -> Bool { (200...299).contains(statusCode) }