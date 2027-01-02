import Foundation

/// 上游 bangumi/BangumiEntryNavigation.kt 的 Swift 对照：点击即导航，详情与播放资源由目的页加载；详情路由转为播放路由。
enum BangumiEntryNavTarget: Equatable {
    case bangumiDetail(seasonId: Int64, epId: Int64 = 0, mediaId: Int64 = 0)
    case bangumiPlayer(seasonId: Int64, epId: Int64 = 0, mediaId: Int64 = 0)
    case other(route: String)
}

func resolveBangumiPlaybackEntry(_ key: BangumiEntryNavTarget) -> BangumiEntryNavTarget {
    switch key {
    case .bangumiDetail(let seasonId, let epId, let mediaId):
        return .bangumiPlayer(seasonId: seasonId, epId: epId, mediaId: mediaId)
    default:
        return key
    }
}

func resolveBangumiEntryRoute(_ key: BangumiEntryNavTarget) -> String? {
    switch key {
    case .bangumiPlayer(let seasonId, let epId, let mediaId):
        return "bangumi/player?seasonId=\(seasonId)&epId=\(epId)&mediaId=\(mediaId)"
    case .bangumiDetail(let seasonId, let epId, let mediaId):
        return "bangumi/detail?seasonId=\(seasonId)&epId=\(epId)&mediaId=\(mediaId)"
    case .other(let route):
        return route.isEmpty ? nil : route
    }
}