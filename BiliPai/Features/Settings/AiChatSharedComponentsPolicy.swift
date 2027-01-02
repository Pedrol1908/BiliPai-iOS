import Foundation

/// 上游 settings/AiChatSharedComponents.kt 的 Swift 对照：AI 聊天共用组件（token 用量格式化、上下文窗口占比、输入框可发送门控）。
func formatAiUsageTokenCount(_ tokens: Int) -> String {
    if tokens >= 1_000_000 { return String(format: "%.1fM", Double(tokens) / 1_000_000.0) }
    if tokens >= 10_000 { return String(format: "%.1fk", Double(tokens) / 1_000.0) }
    if tokens >= 1_000 {
        var value = String(format: "%.2f", Double(tokens) / 1_000.0)
        while value.hasSuffix("0") { value.removeLast() }
        if value.hasSuffix(".") { value.removeLast() }
        return value + "k"
    }
    return String(tokens)
}

func formatAiContextWindowUsageLabel(promptTokens: Int, contextWindowTokens: Int?) -> String? {
    guard promptTokens > 0, let window = contextWindowTokens, window > 0 else { return nil }
    let pct = Double(promptTokens) * 100.0 / Double(window)
    let pctText: String
    if pct < 1.0 {
        pctText = "<1%"
    } else if pct < 10.0 {
        pctText = String(format: "%.1f%%", pct)
    } else {
        pctText = "\(min(Int(pct), 100))%"
    }
    return "上下文 \(formatAiUsageTokenCount(promptTokens))/\(formatAiUsageTokenCount(window)) (\(pctText))"
}

struct AiChatComposerSpec: Equatable {
    var canSend: Bool
    var showsReasoningBlock: Bool
    var reasoningExpanded: Bool
    var inputLength: Int
}

func resolveAiChatComposerSpec(input: String, isStreaming: Bool, reasoningText: String?, reasoningExpanded: Bool) -> AiChatComposerSpec {
    let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
    let reasoning = reasoningText?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return AiChatComposerSpec(canSend: !trimmed.isEmpty && !isStreaming, showsReasoningBlock: !reasoning.isEmpty, reasoningExpanded: reasoningExpanded && !reasoning.isEmpty, inputLength: trimmed.count)
}