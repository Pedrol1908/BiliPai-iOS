import Foundation

/// 上游 AiSummaryRetryPolicy.kt 的 Swift 对照：AI 总结自动重试延迟与次数限制。
enum AiSummaryFetchStatus: Equatable { case available, queued, unauthorized, noSpeech, noSummary, unsupported, retryableFailure, apiError, failure, other }

enum AiSummaryRetryPolicy {
    static let autoRetryDelaysMs: [Int64] = [3000, 8000, 15000, 30000, 60000, 120000]
    static let retryableFailureAutoRetryLimit = 2

    static func resolveRetryDelayMs(queuedRetryCount: Int) -> Int64 {
        resolveRetryDelayMs(queuedRetryCount: queuedRetryCount, isInBackground: false)
    }

    static func resolveRetryDelayMs(queuedRetryCount: Int, isInBackground: Bool) -> Int64 {
        let index = max(queuedRetryCount, 0)
        let base = index < autoRetryDelaysMs.count ? autoRetryDelaysMs[index] : autoRetryDelaysMs.last!
        return isInBackground ? max(base, 15_000) : base
    }

    static func shouldContinueAutoRetry(status: AiSummaryFetchStatus, queuedRetryCount: Int) -> Bool {
        status == .queued && queuedRetryCount < autoRetryDelaysMs.count
    }

    static func shouldRetryRequestFailure(status: AiSummaryFetchStatus, requestRetryCount: Int) -> Bool {
        status == .retryableFailure && requestRetryCount < retryableFailureAutoRetryLimit
    }
}