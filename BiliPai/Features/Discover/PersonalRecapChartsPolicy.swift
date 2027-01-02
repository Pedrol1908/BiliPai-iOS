import Foundation

/// 上游 list/PersonalRecapCharts.kt 的 Swift 对照：年度回顾活跃分桶（按小时桶统计时间戳、越界丢弃、最大值归一与可访问性描述）。
let PERSONAL_RECAP_HOUR_MS: Int64 = 3600 * 1000

func personalRecapActivityBuckets(timestamps: [Int64], startMs: Int64, bucketCount: Int) -> [Int] {
    guard bucketCount > 0 else { return [] }
    var buckets = [Int](repeating: 0, count: bucketCount)
    let end = startMs + Int64(bucketCount) * PERSONAL_RECAP_HOUR_MS
    for ts in timestamps where ts >= startMs && ts < end {
        let index = Int((ts - startMs) / PERSONAL_RECAP_HOUR_MS)
        if buckets.indices.contains(index) { buckets[index] += 1 }
    }
    return buckets
}

func resolvePersonalRecapChartPeak(_ buckets: [Int]) -> Int { buckets.max() ?? 0 }

func resolvePersonalRecapBucketAccessibilityValue(buckets: [Int], index: Int) -> String {
    guard buckets.indices.contains(index) else { return "无数据" }
    let peak = max(resolvePersonalRecapChartPeak(buckets), 1)
    let percent = Int((Double(buckets[index]) / Double(peak) * 100).rounded())
    return "第 \(index + 1) 个时段，活跃度 \(percent)%"
}