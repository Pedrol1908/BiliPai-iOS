import Foundation

/// 上游 FollowingGroupPolicy.kt 的 Swift 对照：关注列表去重合并、分页继续条件、批次发布与缓存复用。
struct FollowingUser: Equatable, Identifiable {
    let mid: Int64
    var name: String? = nil
    var face: String? = nil
    var id: Int64 { mid }
}

enum FollowingGroupPolicy {
    static func mergeFollowingUsersDistinct(currentUsers: [FollowingUser], incomingUsers: [FollowingUser], removedUserMids: Set<Int64>) -> [FollowingUser] {
        var seen = Set<Int64>()
        var result: [FollowingUser] = []
        for user in currentUsers + incomingUsers {
            if user.mid <= 0 || removedUserMids.contains(user.mid) { continue }
            if seen.insert(user.mid).inserted { result.append(user) }
        }
        return result
    }

    static func isFollowingListIncomplete(loadedCount: Int, total: Int) -> Bool {
        total > loadedCount
    }

    static func shouldContinueFollowingPagination(previousCount: Int, mergedCount: Int, incomingCount: Int, total: Int) -> Bool {
        if incomingCount <= 0 { return false }
        if mergedCount <= previousCount { return false }
        return isFollowingListIncomplete(loadedCount: mergedCount, total: total)
    }

    static func shouldPublishFollowingLoadBatch(loadedCount: Int, total: Int, pagesSinceLastPublish: Int, publishIntervalPages: Int) -> Bool {
        if loadedCount >= total { return true }
        return pagesSinceLastPublish >= publishIntervalPages
    }

    static func canReuseFollowingPages(cachedUsers: [FollowingUser], cachedTotal: Int, firstPage: [FollowingUser], serverTotal: Int) -> Bool {
        if firstPage.isEmpty || cachedTotal != serverTotal || cachedUsers.count < firstPage.count { return false }
        for index in firstPage.indices where cachedUsers[index].mid != firstPage[index].mid { return false }
        return true
    }
}