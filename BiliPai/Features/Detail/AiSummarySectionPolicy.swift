import Foundation

/// 上游 video/ui/section/AiSummarySection.kt 的 Swift 对照：AI 摘要区（摘要存在才显示、默认折叠行数、展开/收起、复制、重新生成与加载错误）。
struct AiSummarySectionSpec: Equatable {
    var visible: Bool
    var summary: String?
    var expanded: Bool
    var collapsedMaxLines: Int = 3
    var isLoading: Bool
    var errorMessage: String?
    var canCopy: Bool
    var canRegenerate: Bool
}

func resolveAiSummarySectionSpec(summary: String?, isLoading: Bool, errorMessage: String?, expanded: Bool) -> AiSummarySectionSpec {
    let trimmed = summary?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let error = errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let hasSummary = !trimmed.isEmpty
    return AiSummarySectionSpec(visible: hasSummary || isLoading || !error.isEmpty, summary: hasSummary ? trimmed : nil, expanded: expanded, isLoading: isLoading, errorMessage: error.isEmpty ? nil : error, canCopy: hasSummary, canRegenerate: !isLoading && error.isEmpty)
}

func shouldShowAiSummaryExpandToggle(summary: String, maxLines: Int = 3) -> Bool { summary.count > maxLines * 18 }