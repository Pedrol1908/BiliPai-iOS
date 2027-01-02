import Foundation

/// 上游 audio/screen/ListenVideoCollectionPlayer.kt 的 Swift 对照：听视频合集播放页面状态（按 mediaId/seasonId 加载、加载中/错误重试、当前曲目与返回）。
struct ListenVideoCollectionPlayerSpec: Equatable {
    var mediaId: Int64
    var seasonId: Int64
    var title: String
    var isLoading: Bool
    var error: String?
    var selectedBvid: String?
    var canRetry: Bool
}

func resolveListenVideoCollectionPlayerSpec(mediaId: Int64, seasonId: Int64, title: String, isLoading: Bool, error: String?, tracks: [String], requestedIndex: Int?) -> ListenVideoCollectionPlayerSpec {
    let selected: String?
    if let requestedIndex = requestedIndex, tracks.indices.contains(requestedIndex) { selected = tracks[requestedIndex] } else { selected = tracks.first }
    return ListenVideoCollectionPlayerSpec(mediaId: mediaId, seasonId: seasonId, title: title.isEmpty ? "听视频合集" : title, isLoading: isLoading, error: error, selectedBvid: selected, canRetry: error != nil)
}

func shouldLoadListenVideoCollection(mediaId: Int64, seasonId: Int64) -> Bool { mediaId > 0 || seasonId > 0 }