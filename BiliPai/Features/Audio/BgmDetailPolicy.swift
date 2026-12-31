import Foundation

/// BGM 热度点（对应上游 BgmSongHeat）。
struct BgmSongHeat: Equatable {
    let date: Int64
    let heat: Int
}

struct BgmCommentInfo: Equatable {
    let pageType: Int
}

struct BgmHeatRange: Equatable {
    let minimum: Double
    let maximum: Double
}

/// 上游 BgmDetailPolicy.kt 的 Swift 对照：BGM 热度曲线点过滤/范围与评论类型。
enum BgmDetailPolicy {
    static func resolveBgmHeatPoints(_ points: [BgmSongHeat]) -> [BgmSongHeat] {
        var seen = Set<Int64>()
        var result: [BgmSongHeat] = []
        for point in points where point.date > 0 && point.heat >= 0 {
            if seen.insert(point.date).inserted { result.append(point) }
        }
        return Array(result.sorted { $0.date < $1.date }.suffix(30))
    }

    static func resolveBgmCommentType(_ info: BgmCommentInfo) -> Int {
        info.pageType > 0 ? info.pageType : 47
    }

    static func resolveBgmHeatRange(_ points: [BgmSongHeat]) -> BgmHeatRange {
        guard let minimum = points.map({ $0.heat }).min(), let maximum = points.map({ $0.heat }).max() else {
            return BgmHeatRange(minimum: 0, maximum: 1)
        }
        let minValue = Double(minimum)
        let maxValue = Double(maximum)
        if minValue != maxValue { return BgmHeatRange(minimum: minValue, maximum: maxValue) }
        let padding = max(1.0, minValue * 0.1)
        return BgmHeatRange(minimum: max(minValue - padding, 0), maximum: maxValue + padding)
    }
}