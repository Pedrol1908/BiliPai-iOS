import Foundation

/// 上游 home/HomeFeedContentProcessor.kt 的 Swift 对照：首页 feed 内容处理（按 bvid 去重、加载更多/增量刷新过滤已有项、增量刷新裁成偶数条）。
func trimIncrementalRefreshVideosToEvenCount(_ videos: [String]) -> [String] {
    let size = videos.count
    if size <= 1 || size % 2 == 0 { return videos }
    return Array(videos.dropLast())
}

func selectHomeFeedIncomingVideos(responseVideos: [String], currentVideos: [String], isLoadMore: Bool, isIncrementalRefresh: Bool) -> [String] {
    var seenResponse = Set<String>()
    let responseDistinct = responseVideos.filter { seenResponse.insert($0).inserted }
    let currentSet = Set(currentVideos.filter { !$0.isEmpty })
    let outside = (isLoadMore || isIncrementalRefresh) ? responseDistinct.filter { !currentSet.contains($0) } : responseDistinct
    return isIncrementalRefresh ? trimIncrementalRefreshVideosToEvenCount(outside) : outside
}

func mergeHomeFeedVideos(existing: [String], incoming: [String], prepend: Bool) -> [String] {
    let incomingSet = Set(incoming)
    let base = existing.filter { !incomingSet.contains($0) }
    return prepend ? incoming + base : base + incoming
}