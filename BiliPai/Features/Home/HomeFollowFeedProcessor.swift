import Foundation

/// 上游 HomeFollowFeedProcessor.kt 的 Swift 对照：关注动态转视频卡、时长/统计文本解析与增量刷新合并。
struct HomeFollowAuthor: Equatable {
    var mid: Int64 = 0
    var name: String = ""
    var face: String = ""
}

struct HomeFollowArchive: Equatable {
    var aid: Int64 = 0
    var bvid: String = ""
    var title: String = ""
    var cover: String = ""
    var duration_text: String = ""
    var isChargingExclusive: Bool = false
    var play: String = ""
    var danmaku: String = ""
}

struct HomeFollowMajor: Equatable {
    var archive: HomeFollowArchive? = nil
}

struct HomeFollowModules: Equatable {
    var author: HomeFollowAuthor? = nil
    var major: HomeFollowMajor? = nil
}

struct HomeFollowDynamicItem: Equatable {
    var id_str: String = ""
    var modules: HomeFollowModules = HomeFollowModules()
}

struct HomeFollowVideo: Equatable {
    var id: Int64 = 0
    var bvid: String = ""
    var dynamicId: String = ""
    var aid: Int64 = 0
    var title: String = ""
    var isChargingArc: Bool = false
    var pic: String = ""
    var duration: Int = 0
    var ownerMid: Int64 = 0
    var ownerName: String = ""
    var ownerFace: String = ""
    var view: Int = 0
    var danmaku: Int = 0
}

struct HomeFollowFeedMerge: Equatable {
    let videos: [HomeFollowVideo]
    let insertedCount: Int
    let canPrepend: Bool
}

enum HomeFollowFeedProcessor {
    private static func parseDurationText(_ text: String) -> Int {
        let parts = text.split(separator: ":").map(String.init)
        let values = parts.compactMap { Int($0) }
        if values.count != parts.count { return 0 }
        if values.count == 2 { return values[0] * 60 + values[1] }
        if values.count == 3 { return values[0] * 3600 + values[1] * 60 + values[2] }
        return 0
    }

    private static func parseStatText(_ text: String) -> Int {
        if text.contains("万"), let value = Float(text.replacingOccurrences(of: "万", with: "")) { return Int(value * 10000) }
        if text.contains("亿"), let value = Float(text.replacingOccurrences(of: "亿", with: "")) { return Int(value * 100000000) }
        return Int(text) ?? 0
    }

    private static func keyOf(_ video: HomeFollowVideo) -> String {
        if !video.bvid.isEmpty { return video.bvid }
        return String(video.id)
    }

    static func mapHomeFollowDynamicItemsToVideos(items: [HomeFollowDynamicItem], blockedMids: Set<Int64>) -> [HomeFollowVideo] {
        items.compactMap { item in
            let authorMid = item.modules.author?.mid ?? 0
            if blockedMids.contains(authorMid) { return nil }
            guard let archive = item.modules.major?.archive else { return nil }
            if archive.bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return nil }
            let resolvedAid = archive.aid > 0 ? archive.aid : 0
            return HomeFollowVideo(id: resolvedAid, bvid: archive.bvid, dynamicId: item.id_str.trimmingCharacters(in: .whitespacesAndNewlines), aid: resolvedAid, title: archive.title, isChargingArc: archive.isChargingExclusive, pic: archive.cover, duration: parseDurationText(archive.duration_text), ownerMid: authorMid, ownerName: item.modules.author?.name ?? "", ownerFace: item.modules.author?.face ?? "", view: parseStatText(archive.play), danmaku: parseStatText(archive.danmaku))
        }
    }

    private static func syncFollowChargeBadges(current: [HomeFollowVideo], incoming: [HomeFollowVideo]) -> [HomeFollowVideo] {
        if current.isEmpty || incoming.isEmpty { return current }
        var latest: [String: HomeFollowVideo] = [:]
        for video in incoming { latest[keyOf(video)] = video }
        var updated: [HomeFollowVideo]? = nil
        for (index, video) in current.enumerated() {
            guard let fresh = latest[keyOf(video)] else { continue }
            if fresh.bvid == video.bvid && fresh.isChargingArc != video.isChargingArc {
                if updated == nil { updated = current }
                updated?[index].isChargingArc = fresh.isChargingArc
            }
        }
        return updated ?? current
    }

    private static func appendDistinct(_ existing: [HomeFollowVideo], _ incoming: [HomeFollowVideo]) -> [HomeFollowVideo] {
        var seen = Set(existing.map(keyOf))
        var result = existing
        for video in incoming where seen.insert(keyOf(video)).inserted { result.append(video) }
        return result
    }

    private static func prependDistinct(_ existing: [HomeFollowVideo], _ incoming: [HomeFollowVideo]) -> [HomeFollowVideo] {
        var seen = Set<String>()
        var result: [HomeFollowVideo] = []
        for video in incoming where seen.insert(keyOf(video)).inserted { result.append(video) }
        for video in existing where seen.insert(keyOf(video)).inserted { result.append(video) }
        return result
    }

    static func mergeHomeFollowFeed(currentVideos: [HomeFollowVideo], incomingVideos: [HomeFollowVideo], isLoadMore: Bool, incrementalRefreshEnabled: Bool, usedUpdateBaseline: Bool, forceReplace: Bool, requestVideos: [HomeFollowVideo]? = nil) -> HomeFollowFeedMerge {
        let request = requestVideos ?? currentVideos
        let removedKeys: Set<String>
        if request == currentVideos { removedKeys = [] } else {
            let currentKeys = Set(currentVideos.map(keyOf))
            removedKeys = Set(request.map(keyOf).filter { !currentKeys.contains($0) })
        }
        let eligible = removedKeys.isEmpty ? incomingVideos : incomingVideos.filter { !removedKeys.contains(keyOf($0)) }
        let canPrepend: Bool
        if !forceReplace && (usedUpdateBaseline || (!isLoadMore && incrementalRefreshEnabled)) {
            if currentVideos.isEmpty { canPrepend = true } else {
                let currentBvids = Set(currentVideos.map { $0.bvid })
                let currentIds = Set(currentVideos.map { $0.id })
                canPrepend = eligible.contains { currentBvids.contains($0.bvid) || currentIds.contains($0.id) }
            }
        } else { canPrepend = false }
        let retained = (!forceReplace && (isLoadMore || canPrepend)) ? syncFollowChargeBadges(current: currentVideos, incoming: eligible) : currentVideos
        let merged: [HomeFollowVideo]
        if forceReplace { merged = eligible }
        else if isLoadMore { merged = appendDistinct(retained, eligible) }
        else if canPrepend { merged = prependDistinct(retained, eligible) }
        else { merged = eligible }
        return HomeFollowFeedMerge(videos: merged, insertedCount: max(merged.count - currentVideos.count, 0), canPrepend: canPrepend)
    }
}