import Foundation

/// 上游 StoryFeedPolicy.kt 的 Swift 对照：竖屏故事流条目去重、身份键与续页 aid 推导。
enum StoryFeedPolicy {
    static func resolveStoryItemAid(_ item: StoryFeedItem) -> Int64? {
        let raw = item.playerArgs?.aid?.value ?? item.stat?.aid?.value ?? 0
        let aid = Int64(raw)
        return aid > 0 ? aid : nil
    }

    static func resolveStoryItemBvid(_ item: StoryFeedItem) -> String {
        let primary = (item.bvid ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if !primary.isEmpty { return primary }
        return (item.playerArgs?.bvid ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func storyItemIdentityKeys(_ item: StoryFeedItem) -> [String] {
        var keys: [String] = []
        if let aid = resolveStoryItemAid(item) { keys.append("aid:\(aid)") }
        let bvid = resolveStoryItemBvid(item)
        if !bvid.isEmpty { keys.append("bvid:\(bvid)") }
        let id = Int64(item.id?.value ?? 0)
        if id > 0 { keys.append("id:\(id)") }
        return keys
    }

    static func mergeStoryFeedItems(existingItems: [StoryFeedItem], newItems: [StoryFeedItem]) -> [StoryFeedItem] {
        var seenAids = Set(existingItems.compactMap(resolveStoryItemAid))
        var seenBvids = Set(existingItems.map(resolveStoryItemBvid).filter { !$0.isEmpty })
        var seenIds = Set(existingItems.compactMap { item -> Int64? in
            let value = Int64(item.id?.value ?? 0)
            return value > 0 ? value : nil
        })
        var merged = existingItems
        for item in newItems {
            let aid = resolveStoryItemAid(item)
            let bvid = resolveStoryItemBvid(item)
            let id = Int64(item.id?.value ?? 0)
            let alreadySeen = (aid.map { seenAids.contains($0) } ?? false)
                || (!bvid.isEmpty && seenBvids.contains(bvid))
                || (id > 0 && seenIds.contains(id))
            if alreadySeen { continue }
            merged.append(item)
            if let aid { seenAids.insert(aid) }
            if !bvid.isEmpty { seenBvids.insert(bvid) }
            if id > 0 { seenIds.insert(id) }
        }
        return merged
    }

    static func resolveNextStoryFeedAid(previousAid: Int64, items: [StoryFeedItem]) -> Int64 {
        for item in items.reversed() {
            if let aid = resolveStoryItemAid(item) { return aid }
        }
        return previousAid
    }
}
