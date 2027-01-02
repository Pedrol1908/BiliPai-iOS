import Foundation

/// 上游 audio/viewmodel/ListenVideoCollectionViewModel.kt 的 Swift 对照：听视频合集状态（黑名单过滤、播放选中解析、后台队列每批 10 条刷新、切换合集取消旧任务）。
let LISTEN_VIDEO_BACKGROUND_QUEUE_FLUSH_BATCH_SIZE = 10

struct ListenVideoCollectionState: Equatable {
    var collectionKey: String? = nil
    var loading: Bool = true
    var error: String? = nil
    var tracks: [String] = []
    var selectedTrackIndex: Int? = nil
    var page: Int = 1
    var hasMore: Bool = false
}

func resolveListenVideoFilteredTracks(tracks: [String], blacklist: Set<String>) -> [String] {
    tracks.filter { !blacklist.contains($0) }
}

func resolveListenVideoCollectionStart(_ state: inout ListenVideoCollectionState, key: String) -> Bool {
    if state.collectionKey == key { return false }
    state = ListenVideoCollectionState(collectionKey: key, loading: true, error: nil, tracks: [], selectedTrackIndex: nil, page: 1, hasMore: false)
    return true
}

func shouldFlushListenVideoBackgroundQueue(batchIndex: Int, batchSize: Int = LISTEN_VIDEO_BACKGROUND_QUEUE_FLUSH_BATCH_SIZE) -> Bool {
    batchSize > 0 && batchIndex % batchSize == batchSize - 1
}

func resolveListenVideoPlaybackSelectionIndex(tracks: [String], requested: Int?) -> Int? {
    guard !tracks.isEmpty else { return nil }
    guard let requested = requested, tracks.indices.contains(requested) else { return 0 }
    return requested
}