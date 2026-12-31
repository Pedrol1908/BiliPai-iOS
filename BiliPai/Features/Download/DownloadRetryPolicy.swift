import Foundation

/// 上游 DownloadRetryPolicy.kt 的 Swift 对照：网络失败自动重试退避。
enum DownloadRetryPolicy {
    static let retryDelays: [TimeInterval] = [30, 60]

    /// attempt 从 0 开始：第 1 次退避 30 秒，第 2 次 60 秒，之后不再自动重试。
    static func automaticRetryDelay(attempt: Int) -> TimeInterval? {
        guard attempt >= 0, attempt < retryDelays.count else { return nil }
        return retryDelays[attempt]
    }

    static func isRetryableHTTPStatus(_ status: Int) -> Bool {
        status == 408 || status == 429 || (500...599).contains(status)
    }

    static func isRetryable(_ error: Error) -> Bool {
        let nsError = error as NSError
        guard nsError.domain == NSURLErrorDomain else { return false }
        switch nsError.code {
        case NSURLErrorTimedOut,
             NSURLErrorNetworkConnectionLost,
             NSURLErrorCannotConnectToHost,
             NSURLErrorNotConnectedToInternet,
             NSURLErrorDNSLookupFailed,
             NSURLErrorSecureConnectionFailed,
             NSURLErrorCannotFindHost,
             NSURLErrorInternationalRoamingOff,
             NSURLErrorDataNotAllowed:
            return true
        default:
            return false
        }
    }
}
