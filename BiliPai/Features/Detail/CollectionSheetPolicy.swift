import Foundation

/// 上游 video/ui/components/CollectionSheet.kt 的 Swift 对照：合集选集面板（剧集绝对发布时间 yyyy-MM-dd HH:mm 格式化，pubdate<=0 返回空串）。
func resolveCollectionEpisodeAbsoluteTimeText(pubdateSeconds: Int64) -> String {
    guard pubdateSeconds > 0 else { return "" }
    let formatter = DateFormatter()
    formatter.dateFormat = "yyyy-MM-dd HH:mm"
    return formatter.string(from: Date(timeIntervalSince1970: Double(pubdateSeconds)))
}

func resolveCollectionEpisodePlaybackLabel(episodeIndex: Int, title: String) -> String {
    let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? "第 \(episodeIndex + 1) 集" : trimmed
}