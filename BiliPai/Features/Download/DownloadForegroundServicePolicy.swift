import Foundation

/// 上游 DownloadForegroundServicePolicy.kt 的 Swift 对照：Android 前台服务类型与 Android 15 超时预算。
let ANDROID_15_DATA_SYNC_FOREGROUND_SERVICE_LIMIT_MS: Int64 = 6 * 60 * 60 * 1000
let DOWNLOAD_FOREGROUND_SERVICE_TIMEOUT_SAFETY_BUFFER_MS: Int64 = 15 * 60 * 1000
private let ANDROID_VERSION_Q = 29
private let ANDROID_VERSION_VANILLA_ICE_CREAM = 35
/// ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC = 1 << 0
private let FOREGROUND_SERVICE_TYPE_DATA_SYNC = 1

enum DownloadForegroundServicePolicy {
    static func resolveDownloadForegroundServiceType(sdkInt: Int) -> Int? {
        sdkInt >= ANDROID_VERSION_Q ? FOREGROUND_SERVICE_TYPE_DATA_SYNC : nil
    }

    static func resolveDownloadForegroundWorkTimeoutMs(sdkInt: Int) -> Int64? {
        guard sdkInt >= ANDROID_VERSION_VANILLA_ICE_CREAM else { return nil }
        return ANDROID_15_DATA_SYNC_FOREGROUND_SERVICE_LIMIT_MS - DOWNLOAD_FOREGROUND_SERVICE_TIMEOUT_SAFETY_BUFFER_MS
    }
}