import Foundation

/// 上游 video/companion/VideoFreeAiChatSheet.kt 的 Swift 对照：视频伴读自由聊天面板（防剧透仅 PEAKS、0.85 屏高上限、可见回合按 protectedUntilMs 过滤并倒序、发送门控、最近 6 条完成回合的上下文 token 估算）。
let SPOILER_SAFE_INSIGHTS_SPEC: [String] = ["PEAKS"]
let VIDEO_FREE_CHAT_SHEET_MAX_HEIGHT_FRACTION: Float = 0.85
let VIDEO_FREE_CHAT_CONTEXT_TOKEN_TURN_WINDOW = 6

struct VideoFreeChatTurnVisibilitySpec: Equatable {
    let protectedUntilMs: Int64?
    let isComplete: Bool
}

func resolveVideoFreeChatVisibleTurnsSpec(turns: [VideoFreeChatTurnVisibilitySpec], spoilerSafe: Bool, positionMs: Int64) -> [VideoFreeChatTurnVisibilitySpec] {
    if spoilerSafe {
        return turns.filter { turn in
            guard let protectedUntil = turn.protectedUntilMs else { return false }
            return protectedUntil <= positionMs
        }
    }
    return turns
}

func resolveVideoFreeChatReversedVisibleTurnsSpec(turns: [VideoFreeChatTurnVisibilitySpec], spoilerSafe: Bool, positionMs: Int64) -> [VideoFreeChatTurnVisibilitySpec] {
    Array(resolveVideoFreeChatVisibleTurnsSpec(turns: turns, spoilerSafe: spoilerSafe, positionMs: positionMs).reversed())
}

func canSendVideoFreeChatSpec(configReady: Bool, generating: Bool, insightReady: Bool, draft: String) -> Bool {
    configReady && !generating && (insightReady || !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
}

func estimateVideoFreeChatContextTokensSpec(turns: [VideoFreeChatTurnVisibilitySpec], questionTokens: [Int], answerTokens: [Int], draftTokens: Int, extraTokens: Int = 0) -> Int {
    var total = extraTokens
    let window = turns.suffix(VIDEO_FREE_CHAT_CONTEXT_TOKEN_TURN_WINDOW)
    let startIndex = turns.count - window.count
    for (offset, turn) in window.enumerated() {
        guard turn.isComplete else { continue }
        let idx = startIndex + offset
        if idx < questionTokens.count { total += questionTokens[idx] }
        if idx < answerTokens.count { total += answerTokens[idx] }
    }
    if draftTokens > 0 { total += draftTokens }
    return total
}