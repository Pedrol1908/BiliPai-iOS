import Foundation

/// 上游 plugin/SponsorBlockDailySummaryWorker.kt 的 Swift 对照：SponsorBlock 每日摘要后台任务（配置缺失直接成功；记录为空不通知；唯一周期任务名与通知 ID）。
let SPONSOR_BLOCK_DAILY_SUMMARY_WORK_NAME = "sponsor_block_daily_summary"
let SPONSOR_BLOCK_DAILY_SUMMARY_NOTIFICATION_ID = 0x5B10C

struct SponsorBlockDailySummarySpec: Equatable {
    var hasConfig: Bool
    var recordCount: Int
    var shouldNotify: Bool
    var notificationId: Int = SPONSOR_BLOCK_DAILY_SUMMARY_NOTIFICATION_ID
    var debugsSkippedSegmentsTotal: Int = 0
}

func resolveSponsorBlockDailySummarySpec(hasConfig: Bool, records: [String]) -> SponsorBlockDailySummarySpec {
    if !hasConfig { return SponsorBlockDailySummarySpec(hasConfig: false, recordCount: 0, shouldNotify: false) }
    return SponsorBlockDailySummarySpec(hasConfig: true, recordCount: records.count, shouldNotify: !records.isEmpty, debugsSkippedSegmentsTotal: records.count)
}

func shouldNotifySponsorBlockDailySummary(hasConfig: Bool, recordCount: Int) -> Bool { hasConfig && recordCount > 0 }
func resolveSponsorBlockDailySummaryPeriodicIntervalHours() -> Int { 24 }