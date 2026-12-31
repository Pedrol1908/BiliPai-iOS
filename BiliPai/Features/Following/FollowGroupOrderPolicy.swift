import Foundation

/// 上游 FollowGroupOrderPolicy.kt 的 Swift 对照：自定义关注分组移动、排序与保存替换。
struct FollowGroupItem: Equatable { let tagid: Int64; let name: String? }

enum FollowGroupOrderPolicy {
    static func isSortableFollowGroup(_ id: Int64) -> Bool { id > 0 }

    static func moveFollowGroup(_ groups: [FollowGroupItem], fromId: Int64, toId: Int64) -> [FollowGroupItem] {
        if !isSortableFollowGroup(fromId) || !isSortableFollowGroup(toId) || fromId == toId { return groups }
        var custom = groups.filter { isSortableFollowGroup($0.tagid) }
        guard let from = custom.firstIndex(where: { $0.tagid == fromId }), let to = custom.firstIndex(where: { $0.tagid == toId }) else { return groups }
        let moved = custom.remove(at: from)
        custom.insert(moved, at: to)
        var iterator = custom.makeIterator()
        return groups.map { item in
            if isSortableFollowGroup(item.tagid) { return iterator.next() ?? item }
            return item
        }
    }

    static func applyFollowGroupOrder(_ groups: [FollowGroupItem], order: [Int64]) -> [FollowGroupItem] {
        var positions: [Int64: Int] = [:]
        for (index, value) in order.enumerated() { positions[value] = index }
        var seen = Set<Int64>()
        let unique = groups.filter { seen.insert($0.tagid).inserted }
        let fixed = unique.filter { !isSortableFollowGroup($0.tagid) }
        let custom = unique.filter { isSortableFollowGroup($0.tagid) }.sorted { (positions[$0.tagid] ?? Int.max) < (positions[$1.tagid] ?? Int.max) }
        return fixed + custom
    }

    static func replaceSavedFollowGroups(cached: [FollowGroupItem], ordered: [FollowGroupItem]) -> [FollowGroupItem] {
        var seen = Set<Int64>()
        return (cached.filter { !isSortableFollowGroup($0.tagid) } + ordered.filter { isSortableFollowGroup($0.tagid) }).filter { seen.insert($0.tagid).inserted }
    }
}