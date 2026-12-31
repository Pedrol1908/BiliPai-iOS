import Foundation

/// 上游 MyFollowStatsDetailPolicy.kt 的 Swift 对照：当前类型加载进度与追番/追剧占比。
struct MyFollowStatsDetail: Equatable {
    let currentTypeTotal: Int
    let loadedCount: Int
    let loadedProgress: Float
    let bangumiRatio: Float
    let cinemaRatio: Float
}

enum MyFollowStatsDetailPolicy {
    static func build(stats: MyFollowStats, currentType: Int, loadedCount: Int) -> MyFollowStatsDetail {
        let currentTotal = max(stats.totalForType(currentType), 0)
        let normalizedLoaded = min(max(loadedCount, 0), currentTotal)
        let loadedProgress: Float = currentTotal == 0 ? 0 : Float(normalizedLoaded) / Float(currentTotal)
        let total = max(stats.total, 0)
        let bangumiRatio: Float = total == 0 ? 0 : Float(max(stats.bangumiTotal, 0)) / Float(total)
        let cinemaRatio: Float = total == 0 ? 0 : Float(max(stats.cinemaTotal, 0)) / Float(total)
        return MyFollowStatsDetail(
            currentTypeTotal: currentTotal,
            loadedCount: normalizedLoaded,
            loadedProgress: min(max(loadedProgress, 0), 1),
            bangumiRatio: min(max(bangumiRatio, 0), 1),
            cinemaRatio: min(max(cinemaRatio, 0), 1)
        )
    }
}
