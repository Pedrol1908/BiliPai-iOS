import Foundation

/// 上游 dynamic/DynamicSidebarAvatarPrefetch.kt 的 Swift 对照：关注侧栏可见用户相邻头像预取（可见身份为空表示滚动中或未测量，不发起预取）。
struct DynamicSidebarUserInput: Equatable {
    var uid: Int64
    var avatarUrl: String
}

/// 返回可见用户前后各一名的头像 URL（去重、跳过空 URL）；无可见用户返回空。
func resolveDynamicSidebarNeighborAvatarUrls(users: [DynamicSidebarUserInput], visibleUserIds: [Int64]) -> [String] {
    if visibleUserIds.isEmpty || users.isEmpty { return [] }
    let visibleSet = Set(visibleUserIds)
    var neighborIds = Set<Int64>()
    for (index, user) in users.enumerated() where visibleSet.contains(user.uid) {
        if index > 0 { neighborIds.insert(users[index - 1].uid) }
        if index + 1 < users.count { neighborIds.insert(users[index + 1].uid) }
    }
    neighborIds.subtract(visibleSet)
    guard !neighborIds.isEmpty else { return [] }
    var seenUrls = Set<String>()
    var result: [String] = []
    for user in users where neighborIds.contains(user.uid) {
        let url = user.avatarUrl.trimmingCharacters(in: .whitespacesAndNewlines)
        if !url.isEmpty && seenUrls.insert(url).inserted { result.append(url) }
    }
    return result
}

func resolveDynamicSidebarAvatarPrefetchDelayMs() -> Int64 { 120 }

func shouldPrefetchDynamicSidebarAvatars(visibleUserIds: [Int64], isCancelled: Bool) -> Bool {
    !visibleUserIds.isEmpty && !isCancelled
}