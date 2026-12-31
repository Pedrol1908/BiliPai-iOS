import Foundation

/// 上游 SponsorBlockInsightPolicy.kt 的 Swift 对照：空降助手跳过记录/统计摘要/时段排行/分享文本/时间与节省时长格式化。
enum SponsorBlockSkipTrigger: Equatable { case auto, manual }

struct SponsorBlockVideoSnapshot: Equatable {
    let videoTitle: String
    let bvid: String
    let cid: Int64
    let videoCoverUrl: String
    let upName: String
    let upFaceUrl: String
    let upMid: Int64
}

struct SponsorBlockSkipRecord: Equatable {
    let segmentId: String
    let videoTitle: String
    let bvid: String
    let cid: Int64
    let videoCoverUrl: String
    let upName: String
    let upFaceUrl: String
    let upMid: Int64
    let segmentCategoryName: String
    let startMs: Int64
    let endMs: Int64
    var savedMs: Int64? = nil
    let trigger: SponsorBlockSkipTrigger
    let timestampMs: Int64

    var effectiveSavedMs: Int64 { savedMs ?? max(0, endMs - startMs) }
    var progressText: String { formatSponsorBlockPosition(startMs) + " -> " + formatSponsorBlockPosition(endMs) }
    var savedText: String { formatSponsorBlockSavedDuration(effectiveSavedMs) }
    var triggerLabel: String { trigger == .auto ? "自动" : "手动" }
}

struct SponsorBlockPeriodStat: Equatable {
    let label: String
    let skipCount: Int
    let uniqueVideoCount: Int
    let savedMs: Int64
    var savedText: String { formatSponsorBlockSavedDuration(savedMs) }
}

struct SponsorBlockTopVideo: Equatable { let title: String; let bvid: String; let skipCount: Int }
struct SponsorBlockTopUp: Equatable { let name: String; let mid: Int64; let skipCount: Int; let uniqueVideoCount: Int }

struct SponsorBlockInsightSummary: Equatable {
    let totalSkipCount: Int
    let totalSavedMs: Int64
    let todaySavedMs: Int64
    let uniqueUpCount: Int
    let periodStats: [SponsorBlockPeriodStat]
    let topVideo: SponsorBlockTopVideo?
    let topUp: SponsorBlockTopUp?
    let recentRecords: [SponsorBlockSkipRecord]
    var totalSavedText: String { formatSponsorBlockSavedDuration(totalSavedMs) }
    var todaySavedText: String { formatSponsorBlockSavedDuration(todaySavedMs) }
}

struct SponsorBlockDailySummaryNotification: Equatable { let title: String; let body: String }

func buildSponsorBlockSkipRecord(snapshot: SponsorBlockVideoSnapshot, segmentId: String, segmentCategoryName: String, startMs: Int64, endMs: Int64, trigger: SponsorBlockSkipTrigger, timestampMs: Int64) -> SponsorBlockSkipRecord {
    let safeStart = max(startMs, 0)
    let safeEnd = max(endMs, 0)
    return SponsorBlockSkipRecord(segmentId: segmentId, videoTitle: snapshot.videoTitle, bvid: snapshot.bvid, cid: snapshot.cid, videoCoverUrl: snapshot.videoCoverUrl, upName: snapshot.upName, upFaceUrl: snapshot.upFaceUrl, upMid: snapshot.upMid, segmentCategoryName: segmentCategoryName, startMs: safeStart, endMs: safeEnd, savedMs: max(safeEnd - safeStart, 0), trigger: trigger, timestampMs: timestampMs)
}

func resolveSponsorBlockInsightSummary(records: [SponsorBlockSkipRecord], dayStartMs: Int64, nowMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000), recentLimit: Int = 5) -> SponsorBlockInsightSummary {
    let sorted = records.sorted { $0.timestampMs > $1.timestampMs }
    let uniqueUps = Set(records.map { $0.upMid > 0 ? "mid:\($0.upMid)" : "name:\($0.upName)" })
    return SponsorBlockInsightSummary(
        totalSkipCount: records.count,
        totalSavedMs: records.reduce(Int64(0)) { $0 + $1.effectiveSavedMs },
        todaySavedMs: records.filter { $0.timestampMs >= dayStartMs }.reduce(Int64(0)) { $0 + $1.effectiveSavedMs },
        uniqueUpCount: uniqueUps.count,
        periodStats: buildSponsorBlockPeriodStats(records: records, dayStartMs: dayStartMs, nowMs: nowMs),
        topVideo: resolveSponsorBlockTopVideo(records),
        topUp: resolveSponsorBlockTopUp(records),
        recentRecords: Array(sorted.prefix(max(recentLimit, 1)))
    )
}

func buildSponsorBlockInsightShareText(_ summary: SponsorBlockInsightSummary) -> String {
    let periodText = summary.periodStats.map { "\($0.label): \($0.skipCount) 次 / \($0.uniqueVideoCount) 个视频 / 节省 \($0.savedText)" }.joined(separator: "\n")
    let topVideo: String
    if let top = summary.topVideo { topVideo = "最常跳过视频: \(top.title.isEmpty ? top.bvid : top.title)（\(top.skipCount) 次）" }
    else { topVideo = "最常跳过视频: 暂无" }
    let topUp: String
    if let top = summary.topUp { topUp = "最常命中 UP: \(top.name.isEmpty ? "未知UP" : top.name)（\(top.skipCount) 次，\(top.uniqueVideoCount) 个视频）" }
    else { topUp = "最常命中 UP: 暂无" }
    return ["BiliPai 空降助手统计", "累计跳过 \(summary.totalSkipCount) 次，节省 \(summary.totalSavedText)", periodText, topVideo, topUp].joined(separator: "\n")
}

private func buildSponsorBlockPeriodStats(records: [SponsorBlockSkipRecord], dayStartMs: Int64, nowMs: Int64) -> [SponsorBlockPeriodStat] {
    let oneDayMs: Int64 = 24 * 60 * 60 * 1000
    let periods: [(String, ClosedRange<Int64>)] = [
        ("昨天", (dayStartMs - oneDayMs)...(dayStartMs - 1)),
        ("近一周", (nowMs - 7 * oneDayMs)...nowMs),
        ("近一月", (nowMs - 30 * oneDayMs)...nowMs),
        ("近一年", (nowMs - 365 * oneDayMs)...nowMs),
    ]
    return periods.map { label, range in
        let items = records.filter { range.contains($0.timestampMs) }
        let videos = Set(items.map { $0.bvid.isEmpty ? "cid:\($0.cid)" : $0.bvid })
        return SponsorBlockPeriodStat(label: label, skipCount: items.count, uniqueVideoCount: videos.count, savedMs: items.reduce(Int64(0)) { $0 + $1.effectiveSavedMs })
    }
}

private func resolveSponsorBlockTopVideo(_ records: [SponsorBlockSkipRecord]) -> SponsorBlockTopVideo? {
    let grouped = Dictionary(grouping: records) { $0.bvid.isEmpty ? "cid:\($0.cid)" : $0.bvid }
    guard let best = grouped.max(by: { $0.value.count < $1.value.count }) else { return nil }
    let representative = best.value.max { $0.timestampMs < $1.timestampMs }!
    return SponsorBlockTopVideo(title: representative.videoTitle, bvid: representative.bvid, skipCount: best.value.count)
}

private func resolveSponsorBlockTopUp(_ records: [SponsorBlockSkipRecord]) -> SponsorBlockTopUp? {
    let grouped = Dictionary(grouping: records) { $0.upMid > 0 ? "mid:\($0.upMid)" : "name:\($0.upName)" }
    guard let best = grouped.max(by: { $0.value.count < $1.value.count }) else { return nil }
    let representative = best.value.max { $0.timestampMs < $1.timestampMs }!
    let videos = Set(best.value.map { $0.bvid.isEmpty ? "cid:\($0.cid)" : $0.bvid })
    return SponsorBlockTopUp(name: representative.upName, mid: representative.upMid, skipCount: best.value.count, uniqueVideoCount: videos.count)
}

func formatSponsorBlockPosition(_ positionMs: Int64) -> String {
    let totalSeconds = Int(max(positionMs, 0) / 1000)
    return String(format: "%02d:%02d", totalSeconds / 60, totalSeconds % 60)
}

func formatSponsorBlockSavedDuration(_ durationMs: Int64) -> String {
    let totalSeconds = Int(max(durationMs, 0) / 1000)
    if totalSeconds < 60 { return "\(totalSeconds) 秒" }
    let minutes = totalSeconds / 60
    let seconds = totalSeconds % 60
    return seconds == 0 ? "\(minutes) 分" : "\(minutes) 分 " + String(format: "%02d", seconds) + " 秒"
}

func currentLocalDayStartMs(nowMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000)) -> Int64 {
    let calendar = Calendar.current
    return Int64(calendar.startOfDay(for: Date(timeIntervalSince1970: Double(nowMs) / 1000)).timeIntervalSince1970 * 1000)
}