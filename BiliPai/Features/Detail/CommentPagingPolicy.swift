import Foundation

/// 上游 comment/CommentPagingSession.kt 的 Swift 对照：评论分页请求（页码 + 主列表 continuation + 楼中楼 offset）推进、防环与分页状态发布。
struct CommentPageRequest: Equatable {
    let page: Int
    let continuation: String?
    let offset: String?

    init(page: Int = 1, continuation: String? = nil, offset: String? = nil) {
        self.page = page
        self.continuation = continuation
        self.offset = offset
    }
}

struct CommentPageData: Equatable {
    let cursorIsEnd: Bool
    let mainListContinuation: String?
    let grpcNextOffset: String?

    init(cursorIsEnd: Bool = false, mainListContinuation: String? = nil, grpcNextOffset: String? = nil) {
        self.cursorIsEnd = cursorIsEnd
        self.mainListContinuation = mainListContinuation
        self.grpcNextOffset = grpcNextOffset
    }
}

struct CommentPagingStatus: Equatable {
    let loading: Bool
    let end: Bool
    let failure: String?
}

private func nonBlankCommentToken(_ value: String?) -> String? {
    guard let value, !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
    return value
}

struct CommentPagingState {
    private var seenTokens: Set<String> = []

    mutating func resolveNextRequest(request: CommentPageRequest, data: CommentPageData, mainList: Bool) -> CommentPageRequest? {
        let nextToken: String? = mainList ? data.mainListContinuation : nonBlankCommentToken(data.grpcNextOffset)
        let requestToken: String? = mainList ? request.continuation : request.offset
        if let requestToken { seenTokens.insert(requestToken) }
        let more: Bool
        if data.cursorIsEnd {
            more = false
        } else if mainList {
            if let nextToken { more = !seenTokens.contains(nextToken) } else { more = true }
        } else {
            if let nextToken { more = !seenTokens.contains(nextToken) } else { more = false }
        }
        guard more else { return nil }
        return CommentPageRequest(page: request.page + 1, continuation: data.mainListContinuation, offset: nonBlankCommentToken(data.grpcNextOffset))
    }
}

func shouldEmitNewCommentPages(refreshNotLoading: Bool, pagesCount: Int, appliedCount: Int) -> Bool {
    refreshNotLoading && pagesCount > appliedCount
}

func resolveCommentPagingStatus(appliedCount: Int, refreshLoading: Bool, appendLoading: Bool, appendEndReached: Bool, refreshError: String? = nil, appendError: String? = nil) -> CommentPagingStatus {
    let failure = refreshError ?? appendError
    let loading = (appliedCount == 0 && failure == nil) || refreshLoading || appendLoading
    return CommentPagingStatus(loading: loading, end: appendEndReached, failure: failure)
}