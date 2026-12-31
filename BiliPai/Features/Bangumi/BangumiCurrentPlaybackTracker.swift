import Foundation
import Combine

/// 上游 BangumiCurrentPlaybackTracker.kt 的 Swift 对照：详情与播放器共享当前番剧/剧集身份。
struct BangumiCurrentPlayback: Equatable {
    let seasonId: Int64
    let episodeId: Int64
}

final class BangumiCurrentPlaybackTracker: ObservableObject {
    static let shared = BangumiCurrentPlaybackTracker()
    @Published private(set) var current: BangumiCurrentPlayback?
    private init() {}

    func update(seasonId: Int64, episodeId: Int64) {
        guard seasonId > 0, episodeId > 0 else { return }
        let next = BangumiCurrentPlayback(seasonId: seasonId, episodeId: episodeId)
        if current != next { current = next }
    }
}