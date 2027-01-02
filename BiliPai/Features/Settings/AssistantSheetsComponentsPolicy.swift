import Foundation

/// 上游 settings/AssistantSheetsComponents.kt 的 Swift 对照：AI 助手面板（会话时间相对文案 刚刚/N 分钟前/N 小时前/昨天/MM-dd HH:mm、历史与重生成模型选择）。
func formatAssistantSessionTime(updatedAtMs: Int64, nowMs: Int64) -> String {
    let diff = max(nowMs - updatedAtMs, 0)
    if diff < 60_000 { return "刚刚" }
    if diff < 3_600_000 { return "\(diff / 60_000) 分钟前" }
    if diff < 86_400_000 { return "\(diff / 3_600_000) 小时前" }
    if diff < 172_800_000 { return "昨天" }
    let formatter = DateFormatter()
    formatter.dateFormat = "MM-dd HH:mm"
    return formatter.string(from: Date(timeIntervalSince1970: Double(updatedAtMs) / 1000.0))
}

struct AssistantSheetsSpec: Equatable {
    var sessionCount: Int
    var showsHistorySheet: Bool
    var showsRegenerateModelSheet: Bool
    var previewImageUrl: String?
    var canRegenerate: Bool
}

func resolveAssistantSheetsSpec(sessionCount: Int, historyVisible: Bool, regenerateVisible: Bool, modelCount: Int, previewImageUrl: String?) -> AssistantSheetsSpec {
    let url = previewImageUrl?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return AssistantSheetsSpec(sessionCount: max(sessionCount, 0), showsHistorySheet: historyVisible && sessionCount > 0, showsRegenerateModelSheet: regenerateVisible && modelCount > 0, previewImageUrl: url.isEmpty ? nil : url, canRegenerate: modelCount > 0 && sessionCount > 0)
}