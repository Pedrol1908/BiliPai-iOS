import Foundation

/// 上游 video/playback/policy/NextContinuationPreheater.kt 的 Swift 对照：下一集续播预热（结束前 25s 启动、时长至少 10s、留 1s 余量；按账号+源/目标 bvid 去重）。
let NEXT_CONTINUATION_PREWARM_LEAD_MS: Int64 = 25000
let NEXT_CONTINUATION_MIN_DURATION_MS: Int64 = 10000
let NEXT_CONTINUATION_END_MARGIN_MS: Int64 = 1000

struct NextContinuationPrewarmKey: Hashable {
    var accountScope: String
    var sourceBvid: String
    var sourceCid: Int64
    var targetBvid: String
    var targetCid: Int64
}

func shouldPrewarmNextContinuation(remainingMs: Int64, durationMs: Int64, alreadyPrewarmed: Bool, hasNextTarget: Bool) -> Bool {
    if alreadyPrewarmed || !hasNextTarget { return false }
    if durationMs < NEXT_CONTINUATION_MIN_DURATION_MS { return false }
    return remainingMs <= NEXT_CONTINUATION_PREWARM_LEAD_MS + NEXT_CONTINUATION_END_MARGIN_MS && remainingMs > 0
}

func resolveNextContinuationPrewarmKey(accountScope: String, sourceBvid: String, sourceCid: Int64, targetBvid: String, targetCid: Int64) -> NextContinuationPrewarmKey {
    NextContinuationPrewarmKey(accountScope: accountScope, sourceBvid: sourceBvid, sourceCid: sourceCid, targetBvid: targetBvid, targetCid: targetCid)
}

func shouldCancelNextContinuationPrewarmOnAccountChange(keyAccountScope: String, currentAccountScope: String) -> Bool {
    keyAccountScope != currentAccountScope
}