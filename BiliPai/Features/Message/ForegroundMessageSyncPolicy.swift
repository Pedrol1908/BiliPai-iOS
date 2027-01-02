import Foundation

/// 上游 message/ForegroundMessageSync.kt 的 Swift 对照：前台消息同步（仅前台 RESUMED 且窗口聚焦才轮询；按账号与私信会话键过滤新会话；未读数与广播回退重试）。
struct ForegroundMessageSyncSpec: Equatable {
    var active: Bool
    var accountMid: Int64
    var pollIntervalMs: Int64 = 15000
    var timeoutMs: Int64 = 8000
    var onlyWhenWindowFocused: Bool = true
    var usesGrpcBroadcastFallback: Bool = true
}

func resolveForegroundMessageSyncSpec(accountMid: Int64, lifecycleResumed: Bool, windowFocused: Bool, screenOnForeground: Bool) -> ForegroundMessageSyncSpec {
    let active = accountMid > 0 && lifecycleResumed && screenOnForeground && (!windowFocused ? false : true)
    return ForegroundMessageSyncSpec(active: active, accountMid: accountMid)
}

func filterNewForegroundPrivateSessions(existingKeys: Set<String>, fetched: [String]) -> [String] {
    var result: [String] = []
    var seen = existingKeys
    for session in fetched where seen.insert(session).inserted { result.append(session) }
    return result
}

func shouldRetryForegroundMessageSyncAfterFailure(failed: Bool, retries: Int, maxRetries: Int = 2) -> Bool { failed && retries < maxRetries }