import Foundation

/// 上游 HomeFeedMergePolicy.kt 的 Swift 对照：多源推荐流按顺序轮询交错合并与内容身份去重。
enum HomeFeedMergePolicy {
    static func mergeFeeds(web: [FeedItem], app: [FeedItem]) -> [FeedItem] { mergeOrderedFeeds([app, web]) }

    static func keyOf(_ item: FeedItem) -> String {
        if let bvid = item.bvid, !bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return "bvid:\(bvid)" }
        if let aid = item.aid?.value, aid > 0 { return "aid:\(aid)" }
        let ownerMid = item.owner?.mid?.value ?? 0
        return "\(ownerMid):\(item.title ?? ""):\(item.pubdate?.value ?? 0)"
    }

    static func mergeOrderedFeeds(_ orderedFeeds: [[FeedItem]]) -> [FeedItem] {
        let nonEmpty = orderedFeeds.filter { !$0.isEmpty }
        if nonEmpty.isEmpty { return [] }
        if nonEmpty.count == 1 { return nonEmpty[0] }
        var indices: [String: Int] = [:]
        var merged: [FeedItem] = []
        let maxLen = nonEmpty.map { $0.count }.max() ?? 0
        for i in 0..<maxLen {
            for feed in nonEmpty where i < feed.count {
                let item = feed[i]
                let key = keyOf(item)
                if let index = indices[key] {
                    let retained = merged[index]
                    let retainedMid = retained.owner?.mid?.value ?? 0
                    let itemMid = item.owner?.mid?.value ?? 0
                    let retainedFace = retained.owner?.face ?? ""
                    let itemFace = item.owner?.face ?? ""
                    if retainedMid > 0 && retainedMid == itemMid && retainedFace.isEmpty && !itemFace.isEmpty {
                        merged[index] = FeedItem(bvid: retained.bvid, aid: retained.aid, cid: retained.cid, title: retained.title, pic: retained.pic, desc: retained.desc, duration: retained.duration, pubdate: retained.pubdate, owner: Owner(mid: retained.owner?.mid, name: retained.owner?.name, face: itemFace), stat: retained.stat)
                    }
                } else {
                    indices[key] = merged.count
                    merged.append(item)
                }
            }
        }
        return merged
    }
}