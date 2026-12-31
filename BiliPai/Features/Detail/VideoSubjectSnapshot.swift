import Foundation

/// 上游 VideoSubjectSnapshot.kt 的 Swift 对照：视频主体身份快照与代次推进条件。
struct VideoSubjectSnapshot: Equatable {
    let bvid: String
    let cid: Int64
    let aid: Int64
    let ownerMid: Int64
    let title: String
    let coverUrl: String
    let durationMs: Int64
    var isRepost: Bool = false
    let generation: Int64
}

enum VideoSubjectSnapshotPolicy {
    static func shouldAdvanceGeneration(previous: VideoSubjectSnapshot?, bvid: String, cid: Int64, aid: Int64) -> Bool {
        guard let previous else { return true }
        return previous.bvid != bvid || previous.cid != cid || previous.aid != aid
    }
}