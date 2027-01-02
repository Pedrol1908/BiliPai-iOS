import Foundation

/// 上游 list/HistoryMemoryCard.kt 的 Swift 对照：历史记忆卡（标题/封面/观看进度、撤销/移除关闭按钮、趋势图与 AI 摘要入口、进入完整历史）。
struct HistoryMemoryCardSpec: Equatable {
    var historyId: String
    var title: String
    var coverUrl: String?
    var watchedProgress: Float
    var watchedAtLabel: String
    var canRemove: Bool = true
    var canOpenTrends: Bool = true
    var canOpenAiSummary: Bool = true
    var canOpenDetail: Bool = true
}

func resolveHistoryMemoryCardSpec(historyId: String, title: String, coverUrl: String?, positionSeconds: Double, durationSeconds: Double, watchedAtLabel: String) -> HistoryMemoryCardSpec {
    let progress: Float
    if durationSeconds > 0 { progress = Float(min(max(positionSeconds / durationSeconds, 0), 1)) } else { progress = 0 }
    let url = coverUrl?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return HistoryMemoryCardSpec(historyId: historyId, title: title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "历史记录" : title, coverUrl: url.isEmpty ? nil : url, watchedProgress: progress, watchedAtLabel: watchedAtLabel)
}

func shouldConfirmHistoryRemoval() -> Bool { true }