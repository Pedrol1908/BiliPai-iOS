import Foundation

/// 上游 PersonalRecapUpSortPolicy.kt 的 Swift 对照：年度回顾 UP 主排序与占比。
struct PersonalUpRecap: Equatable { let mid: Int64; let watchCount: Int; let totalDurationSec: Int64 }
struct PersonalVideoRecapStats: Equatable { let videoCount: Int; let totalDurationSec: Int64 }
enum PersonalRecapUpSortOrder: String, CaseIterable {
    case videoCount, estimatedDuration
    var label: String { self == .videoCount ? "按视频数" : "按估算观看时长" }
    var shareLabel: String { self == .videoCount ? "视频数占比" : "估算时长占比" }
}

enum PersonalRecapUpSortPolicy {
    static func sortUps(_ ups: [PersonalUpRecap], order: PersonalRecapUpSortOrder) -> [PersonalUpRecap] {
        ups.sorted { lhs, rhs in
            if order == .videoCount {
                if lhs.watchCount != rhs.watchCount { return lhs.watchCount > rhs.watchCount }
                if lhs.totalDurationSec != rhs.totalDurationSec { return lhs.totalDurationSec > rhs.totalDurationSec }
            } else {
                if lhs.totalDurationSec != rhs.totalDurationSec { return lhs.totalDurationSec > rhs.totalDurationSec }
                if lhs.watchCount != rhs.watchCount { return lhs.watchCount > rhs.watchCount }
            }
            return lhs.mid < rhs.mid
        }
    }

    static func share(up: PersonalUpRecap, stats: PersonalVideoRecapStats, order: PersonalRecapUpSortOrder) -> Float? {
        switch order {
        case .videoCount:
            return stats.videoCount > 0 ? Float(up.watchCount) / Float(stats.videoCount) : nil
        case .estimatedDuration:
            return stats.totalDurationSec > 0 ? Float(up.totalDurationSec) / Float(stats.totalDurationSec) : nil
        }
    }
}