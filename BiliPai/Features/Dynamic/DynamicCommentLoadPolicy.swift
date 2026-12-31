import Foundation

/// 上游 dynamic/DynamicCommentLoadPolicy.kt 的 Swift 对照：动态评论首页每页 30 条、多候选补拉结果择优与触底加载更多门控。
let DYNAMIC_COMMENT_PAGE_SIZE = 30

struct DynamicCommentPayload: Equatable {
    var replies: [Int64]
    var totalCount: Int
    var pinnedReplyIds: Set<Int64> = []
}

struct DynamicCommentLoadAttempt: Equatable {
    var target: DynamicCommentTarget
    var replies: [Int64]
    var totalCount: Int
    var candidateIndex: Int
    var nextPage: Int = 2
    var isEnd: Bool = true
    var grpcNextOffset: String? = nil
    var pinnedReplyIds: Set<Int64> = []
}

/// 置顶（top）优先、可选热门、再普通评论，按 rpid 去重；总数取 API 总数、fallbackCount 与去重后条数三者最大值。
func resolveDynamicCommentPayload(topReplyIds: [Int64], hotReplyIds: [Int64] = [], replyIds: [Int64] = [], allCount: Int = 0, fallbackCount: Int = 0, includeHotReplies: Bool = true) -> DynamicCommentPayload {
    var seen = Set<Int64>()
    var replies: [Int64] = []
    let combined = topReplyIds + (includeHotReplies ? hotReplyIds : []) + replyIds
    for id in combined where seen.insert(id).inserted { replies.append(id) }
    return DynamicCommentPayload(replies: replies, totalCount: max(allCount, fallbackCount, replies.count), pinnedReplyIds: Set(topReplyIds))
}

/// 多个补拉候选的优先级：有评论 > 有总数 > 其他；同档先按与期望总数的差、再按候选顺序，最后总数/评论数多者优先。
func selectPreferredDynamicCommentAttempt(attempts: [DynamicCommentLoadAttempt], expectedCount: Int = 0) -> DynamicCommentLoadAttempt? {
    attempts.min { a, b in
        func rank(_ attempt: DynamicCommentLoadAttempt) -> Int {
            if !attempt.replies.isEmpty { return 0 }
            if attempt.totalCount > 0 { return 1 }
            return 2
        }
        let rankA = rank(a), rankB = rank(b)
        if rankA != rankB { return rankA < rankB }
        let diffA = (expectedCount > 0 && a.totalCount > 0) ? abs(a.totalCount - expectedCount) : 0
        let diffB = (expectedCount > 0 && b.totalCount > 0) ? abs(b.totalCount - expectedCount) : 0
        if diffA != diffB { return diffA < diffB }
        if a.candidateIndex != b.candidateIndex { return a.candidateIndex < b.candidateIndex }
        if a.totalCount != b.totalCount { return a.totalCount > b.totalCount }
        if a.replies.count != b.replies.count { return a.replies.count > b.replies.count }
        return false
    }
}

/// 显示总数可能未知、滞后或包含楼中楼，不能充当分页边界；仅在距末尾 4 项内且无请求进行中时触发加载更多。
func shouldLoadMoreDynamicDetailComments(lastVisibleIndex: Int, itemCount: Int, hasMore: Bool, isLoading: Bool, isLoadingMore: Bool) -> Bool {
    if isLoading || isLoadingMore { return false }
    if itemCount <= 0 || lastVisibleIndex < 0 { return false }
    if !hasMore { return false }
    return lastVisibleIndex >= itemCount - 4
}