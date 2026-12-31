import Foundation

/// 上游 MyFollowStats.kt 的 Swift 对照：追番/追剧总数模型。
struct MyFollowStats: Equatable {
    var bangumiTotal: Int = 0
    var cinemaTotal: Int = 0

    var total: Int { bangumiTotal + cinemaTotal }

    func totalForType(_ type: Int) -> Int {
        type == 1 ? bangumiTotal : cinemaTotal
    }

    static func build(bangumiTotal: Int, cinemaTotal: Int) -> MyFollowStats {
        MyFollowStats(bangumiTotal: max(bangumiTotal, 0), cinemaTotal: max(cinemaTotal, 0))
    }

    func updating(type: Int, total: Int) -> MyFollowStats {
        let clamped = max(total, 0)
        if type == 1 {
            return MyFollowStats(bangumiTotal: clamped, cinemaTotal: cinemaTotal)
        }
        return MyFollowStats(bangumiTotal: bangumiTotal, cinemaTotal: clamped)
    }
}
