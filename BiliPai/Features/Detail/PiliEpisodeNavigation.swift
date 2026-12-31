import Foundation

/// 上游 PiliEpisodeNavigation.kt 的 Swift 对照：分P/外部队列/合集/相关推荐的上一集下一集解析。
struct PiliEpisodeNavigationEntry: Equatable { let bvid: String; let cid: Int64; var pageIndex: Int? = nil }

enum PiliEpisodeNavigation {
    static func resolvePiliEpisodeNavigation(pages: [PiliEpisodeNavigationEntry], outer: [PiliEpisodeNavigationEntry], related: [PiliEpisodeNavigationEntry], externalPlaylist: [PiliEpisodeNavigationEntry]?, currentBvid: String, currentCid: Int64, forward: Bool, reversePages: Bool, reverseOuter: Bool, loop: Bool, autoContinue: Bool) -> PiliEpisodeNavigationEntry? {
        let direction = forward ? 1 : -1
        func candidate(_ items: [PiliEpisodeNavigationEntry], _ index: Int, _ step: Int, _ wrap: Bool) -> PiliEpisodeNavigationEntry? {
            guard items.indices.contains(index) else { return nil }
            let next = index + step
            let target: PiliEpisodeNavigationEntry?
            if items.indices.contains(next) { target = items[next] }
            else if wrap && !items.isEmpty { target = items[((next % items.count) + items.count) % items.count] }
            else { target = nil }
            if let target, target.bvid == currentBvid && target.cid == currentCid { return nil }
            return target
        }
        let pageIndex = pages.firstIndex(where: { $0.bvid == currentBvid && $0.cid == currentCid }) ?? -1
        if let result = candidate(pages, pageIndex, direction * (reversePages ? -1 : 1), loop && externalPlaylist == nil && outer.isEmpty) { return result }
        if let externalPlaylist {
            let exact = externalPlaylist.firstIndex(where: { $0.bvid == currentBvid && $0.cid == currentCid })
            let index = exact >= 0 ? exact : (externalPlaylist.firstIndex(where: { $0.bvid == currentBvid }) ?? -1)
            return candidate(externalPlaylist, index, direction, loop)
        }
        let exactOuter = outer.firstIndex(where: { $0.bvid == currentBvid && $0.cid == currentCid })
        let outerIndex = exactOuter ?? outer.firstIndex(where: { $0.bvid == currentBvid }) ?? -1
        if let result = candidate(outer, outerIndex, direction * (reverseOuter ? -1 : 1), loop) { return result }
        if forward && autoContinue { return related.first(where: { $0.bvid != currentBvid }) }
        return nil
    }
}