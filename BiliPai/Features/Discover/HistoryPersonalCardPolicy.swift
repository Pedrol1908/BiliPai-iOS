import Foundation

/// 上游 list/HistoryPersonalCard.kt 的 Swift 对照：历史记录个人卡（6 类业务标签、统计位置 HIDDEN/INFO/COVER 跟随封面设置、仅 ARCHIVE 且视频 id>0 可加稍后再看）。
func resolveHistoryKindLabel(business: String) -> String {
    switch business {
    case "ARCHIVE": return "视频"
    case "PGC": return "番剧"
    case "CHEESE": return "课堂"
    case "LIVE": return "直播"
    case "ARTICLE": return "专栏"
    default: return "未知"
    }
}

func resolvePersonalCardPlaybackStatPlacementSpec(enabled: Bool, compactOnCover: Bool) -> String {
    if !enabled { return "HIDDEN" }
    return compactOnCover ? "COVER" : "INFO"
}

func canAddHistoryToWatchLater(business: String, videoId: Int64) -> Bool {
    business == "ARCHIVE" && videoId > 0
}

func resolveHistoryProgressLabelSpec(progress: Int, duration: Int) -> String? {
    guard duration > 0, progress > 0 else { return nil }
    let clamped = min(progress, duration)
    return String(format: "%d:%02d / %d:%02d", clamped / 60, clamped % 60, duration / 60, duration % 60)
}