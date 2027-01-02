import Foundation

/// 上游 bangumi/BangumiHubContent.kt 的 Swift 对照：番剧中心（海报 0.75 宽高比、网格滚动状态三元组 saver 编解码与频道 pager 初始/切换判定）。
let BANGUMI_POSTER_ASPECT_RATIO: Float = 0.75

struct BangumiGridScrollStateSpec: Equatable {
    let key: String
    let firstVisibleItemIndex: Int
    let firstVisibleItemScrollOffset: Int
}

func encodeBangumiGridStatesSpec(_ states: [BangumiGridScrollStateSpec]) -> [Any] {
    var out: [Any] = []
    for state in states {
        out.append(state.key)
        out.append(state.firstVisibleItemIndex)
        out.append(state.firstVisibleItemScrollOffset)
    }
    return out
}

func decodeBangumiGridStatesSpec(_ values: [Any]) -> [BangumiGridScrollStateSpec] {
    var result: [BangumiGridScrollStateSpec] = []
    var i = 0
    while i + 2 < values.count {
        if let key = values[i] as? String, let index = values[i + 1] as? Int, let offset = values[i + 2] as? Int {
            result.append(BangumiGridScrollStateSpec(key: key, firstVisibleItemIndex: index, firstVisibleItemScrollOffset: offset))
        }
        i += 3
    }
    return result
}

func resolveBangumiChannelPagerInitialPageSpec(channelOrdinal: Int) -> Int {
    max(channelOrdinal, 0)
}

func shouldAnimateBangumiChannelPagerSelectionSpec(enabled: Bool, currentPage: Int, targetOrdinal: Int) -> Bool {
    enabled && currentPage != targetOrdinal
}