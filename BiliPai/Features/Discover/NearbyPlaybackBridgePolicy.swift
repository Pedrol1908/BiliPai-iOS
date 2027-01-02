import Foundation

/// 上游 nearby/NearbyPlaybackBridge.kt 的 Swift 对照：设备接力队列窗口（最多 24 条/前留 6 条历史、标题 120 字与 UP 名 48 字截断、番剧 epId/季与视频 BV/CID 匹配规则）。
let NEARBY_MAX_QUEUE_ITEMS = 24
let NEARBY_MAX_QUEUE_BEFORE_ITEMS = 6

struct NearbyQueueWindowSpec: Equatable {
    var startIndex: Int
    var endIndex: Int
    var windowCount: Int
    var mappedCurrentIndex: Int
    var totalCount: Int
}

func sliceNearbyQueueWindowSpec(playlistCount: Int, matchedIndex: Int) -> NearbyQueueWindowSpec? {
    if playlistCount <= 1 { return nil }
    if matchedIndex < 0 || matchedIndex >= playlistCount { return nil }
    let start = max(matchedIndex - NEARBY_MAX_QUEUE_BEFORE_ITEMS, 0)
    let endExclusive = min(start + NEARBY_MAX_QUEUE_ITEMS, playlistCount)
    let adjustedStart = max(endExclusive - NEARBY_MAX_QUEUE_ITEMS, 0)
    let count = endExclusive - adjustedStart
    if count <= 1 { return nil }
    let mappedCurrent = matchedIndex - adjustedStart
    if mappedCurrent < 0 || mappedCurrent >= count { return nil }
    return NearbyQueueWindowSpec(startIndex: adjustedStart, endIndex: endExclusive, windowCount: count, mappedCurrentIndex: mappedCurrent, totalCount: playlistCount)
}

func matchesNearbyPlaylistItemSpec(mediaIsBangumi: Bool, mediaEpId: Int64, mediaSeasonId: Int64?, mediaIsVideo: Bool, mediaBvid: String, mediaCid: Int64, itemIsBangumi: Bool, itemEpId: Int64, itemSeasonId: Int64?, itemBvid: String, itemCid: Int64) -> Bool {
    if mediaIsBangumi {
        return itemIsBangumi && itemEpId == mediaEpId && (itemSeasonId == nil || itemSeasonId == mediaSeasonId)
    }
    if mediaIsVideo {
        return !itemIsBangumi && itemBvid.lowercased() == mediaBvid.lowercased() && (itemCid <= 0 || itemCid == mediaCid)
    }
    return false
}

func formatNearbyQueueTitle(_ title: String) -> String { String(title.prefix(120)) }
func formatNearbyQueueOwner(_ owner: String) -> String { String(owner.prefix(48)) }