import Foundation

/// 上游 video/player/PiliVideoContentActions.kt 的 Swift 对照：Pili 自宿主视频操作（稍后看/笔记/下载/收藏封面四动作与笔记时间戳 cid/分P索引/秒数构建）。
struct PiliVideoContentActionsSpec: Equatable {
    var bvid: String
    var aid: Int64
    var cid: Int64
    var isLoggedIn: Bool
    var canWatchLater: Bool
    var canShowNotes: Bool
    var canDownloadVideo: Bool
    var pageCount: Int
}

func resolvePiliVideoContentActionsSpec(bvid: String, aid: Int64, cid: Int64, isLoggedIn: Bool, pageCount: Int) -> PiliVideoContentActionsSpec {
    let hasIdentity = cid > 0 && !bvid.isEmpty
    return PiliVideoContentActionsSpec(bvid: bvid, aid: aid, cid: cid, isLoggedIn: isLoggedIn, canWatchLater: hasIdentity && isLoggedIn, canShowNotes: hasIdentity, canDownloadVideo: hasIdentity && isLoggedIn, pageCount: max(pageCount, 0))
}

struct PiliVideoNoteTimestampSpec: Equatable {
    var seconds: Int64
    var cid: Int64
    var index: Int
    var cidCount: Int
}

func buildPiliVideoNoteTimestamp(cid: Int64, pageCids: [Int64], positionMs: Int64) -> PiliVideoNoteTimestampSpec? {
    if cid <= 0 { return nil }
    let index = pageCids.firstIndex(of: cid)
    if !pageCids.isEmpty && index == nil { return nil }
    return PiliVideoNoteTimestampSpec(seconds: max(positionMs, 0) / 1000, cid: cid, index: index ?? 0, cidCount: max(pageCids.count, 1))
}