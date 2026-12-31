import Foundation

/// 上游 VideoInteractionStatusRetry.kt 的 Swift 对照：互动状态查询最多重试 3 次，超时 8 秒。
enum VideoInteractionStatusRetry {
    static let maxAttempts = 3
    static let timeoutNanoseconds: UInt64 = 8_000_000_000

    static func queryVideoInteractionStatusWithRetry(isCurrent: @escaping () -> Bool, query: @escaping () async -> Result<Bool, Error>) async -> Result<Bool, Error> {
        var lastResult: Result<Bool, Error> = .failure(NSError(domain: "bilipai.interaction", code: -1, userInfo: [NSLocalizedDescriptionKey: "互动状态尚未确认"]))
        for attempt in 0..<maxAttempts {
            if attempt > 0 { try? await Task.sleep(nanoseconds: UInt64(attempt) * 1_000_000_000) }
            if !isCurrent() {
                return .failure(NSError(domain: "bilipai.interaction", code: -2, userInfo: [NSLocalizedDescriptionKey: "互动查询已过期"]))
            }
            let outcome: Result<Bool, Error>? = await withTaskGroup(of: Result<Bool, Error>?.self) { group in
                group.addTask { await query() }
                group.addTask {
                    try? await Task.sleep(nanoseconds: timeoutNanoseconds)
                    return nil
                }
                let first = await group.next() ?? nil
                group.cancelAll()
                return first
            }
            lastResult = outcome ?? .failure(NSError(domain: "bilipai.interaction", code: -3, userInfo: [NSLocalizedDescriptionKey: "互动状态查询超时"]))
            if case .success = lastResult { return lastResult }
        }
        return lastResult
    }
}