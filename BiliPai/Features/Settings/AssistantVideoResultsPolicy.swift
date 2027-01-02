import Foundation

/// 上游 settings/AssistantVideoResults.kt 的 Swift 对照：助手视频结果列表（结果项标题/封面/时长/播放数、点击播放、展开更多与空态）。
struct AssistantVideoResultItemSpec: Equatable {
    var bvid: String
    var title: String
    var coverUrl: String?
    var durationLabel: String
    var playCountLabel: String?
}

struct AssistantVideoResultsSpec: Equatable {
    var items: [AssistantVideoResultItemSpec]
    var showsEmptyState: Bool
    var canExpandMore: Bool
    var expanded: Bool
    var visibleCount: Int
}

func formatAssistantVideoDuration(_ seconds: Int) -> String {
    let s = max(seconds, 0)
    if s >= 3600 { return String(format: "%d:%02d:%02d", s / 3600, (s % 3600) / 60, s % 60) }
    return String(format: "%d:%02d", s / 60, s % 60)
}

func resolveAssistantVideoResultsSpec(items: [AssistantVideoResultItemSpec], expanded: Bool, collapsedLimit: Int = 3) -> AssistantVideoResultsSpec {
    let limit = max(collapsedLimit, 1)
    return AssistantVideoResultsSpec(items: items, showsEmptyState: items.isEmpty, canExpandMore: items.count > limit, expanded: expanded, visibleCount: expanded ? items.count : min(items.count, limit))
}

func shouldPlayAssistantVideoResultOnTap(bvid: String) -> Bool { !bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }