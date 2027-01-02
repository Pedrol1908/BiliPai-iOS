import Foundation

/// 上游 plugin/SponsorBlockInsightSection.kt 的 Swift 对照：空降洞察面板（周期跳过率 0.08..1 下限钳制、跳过记录 yyyy-MM-dd HH:mm:ss 时间格式）。
let SPONSOR_INSIGHT_MIN_SKIP_RATIO: Float = 0.08

func computePeriodSkipRatioSpec(skipCount: Int, maxSkipCount: Int) -> Float {
    if skipCount <= 0 || maxSkipCount <= 0 { return 0 }
    return min(max(Float(skipCount) / Float(maxSkipCount), SPONSOR_INSIGHT_MIN_SKIP_RATIO), 1)
}

func formatSponsorBlockInsightRecordTime(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
    return formatter.string(from: date)
}