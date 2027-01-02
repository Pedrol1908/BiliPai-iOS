import Foundation

/// 上游 list/HistoryRecapCard.kt 的 Swift 对照：历史回顾卡片（今日/本周/本月窗口、观看时长文案、UP 排行展开与快照缓存）。
enum PersonalRecapWindowKind: String, Equatable, CaseIterable {
    case today = "TODAY"
    case week = "WEEK"
    case month = "MONTH"
}

struct HistoryRecapSnapshotSpec: Equatable {
    var window: PersonalRecapWindowKind
    var watchedSeconds: Int64
    var videoCount: Int
    var rssCount: Int
    var topUpNames: [String]
    var expanded: Bool
    var videoUnavailable: Bool
}

func formatRecapDuration(totalSec: Int64) -> String {
    let safe = max(totalSec, 0)
    let hours = safe / 3600
    let minutes = (safe % 3600) / 60
    if hours > 0 { return String(format: "约 %lld 小时", hours) }
    if minutes > 0 { return String(format: "约 %lld 分钟", minutes) }
    if safe > 0 { return "不足 1 分钟" }
    return ""
}

func resolveHistoryRecapSnapshotSpec(window: PersonalRecapWindowKind, watchedSeconds: Int64, videoCount: Int, rssCount: Int, topUpNames: [String], expanded: Bool, videoUnavailable: Bool) -> HistoryRecapSnapshotSpec {
    HistoryRecapSnapshotSpec(window: window, watchedSeconds: max(watchedSeconds, 0), videoCount: max(videoCount, 0), rssCount: max(rssCount, 0), topUpNames: topUpNames, expanded: expanded, videoUnavailable: videoUnavailable && videoCount == 0)
}

func shouldShowHistoryRecapAllUpsButton(topCount: Int, totalCount: Int) -> Bool { totalCount > topCount && topCount > 0 }