import Foundation

/// 上游 settings/SettingsAssistantHistoryStore.kt 的 Swift 对照：助手历史持久化（会话上限 30、每会话 24 轮、答案 12000 字符/推理 6000 字符截断、敏感密钥检查与串行写入）。
let ASSISTANT_HISTORY_MAX_SESSIONS = 30
let ASSISTANT_HISTORY_MAX_TURNS_PER_SESSION = 24
let ASSISTANT_HISTORY_MAX_ANSWER_CHARS = 12000
let ASSISTANT_HISTORY_MAX_REASONING_CHARS = 6000

func resolveAssistantPersistedAnswer(_ text: String) -> String {
    if text.count <= ASSISTANT_HISTORY_MAX_ANSWER_CHARS { return text }
    return String(text.prefix(ASSISTANT_HISTORY_MAX_ANSWER_CHARS))
}

func resolveAssistantPersistedReasoning(_ text: String) -> String {
    if text.count <= ASSISTANT_HISTORY_MAX_REASONING_CHARS { return text }
    return String(text.prefix(ASSISTANT_HISTORY_MAX_REASONING_CHARS))
}

func resolveAssistantPersistedSessions(_ sessions: [String]) -> [String] { Array(sessions.suffix(ASSISTANT_HISTORY_MAX_SESSIONS)) }
func resolveAssistantPersistedTurns(_ turns: [String]) -> [String] { Array(turns.suffix(ASSISTANT_HISTORY_MAX_TURNS_PER_SESSION)) }

func shouldRejectAssistantHistoryContainingSecret(_ text: String) -> Bool {
    let lower = text.lowercased()
    return lower.contains("sk-") && lower.contains("api_key")
}