import Foundation

/// 上游 video/screen/VideoDetailRouteCommentEffect.kt 的 Swift 对照：路由评论定位决策（命中根评论打开、未命中且加载完成回退、加载中等待）。
enum VideoDetailRouteCommentDecision: Equatable {
    case ignore
    case waitForReplies
    case openRootReply(rootReplyId: Int64, targetReplyId: Int64)
    case fallbackRoute(rootReplyId: Int64, targetReplyId: Int64)
}

struct VideoDetailRouteCommentInput: Equatable {
    let rootReplyId: Int64
    let targetReplyId: Int64
    let handled: Bool
    let threadVisible: Bool
    let repliesLoading: Bool
    let availableRootReplyIds: [Int64]
    let routeFallbackAvailable: Bool
}

func resolveVideoDetailRouteCommentDecision(_ input: VideoDetailRouteCommentInput) -> VideoDetailRouteCommentDecision {
    if (input.rootReplyId <= 0 && input.targetReplyId <= 0) || input.handled { return .ignore }
    if input.threadVisible { return .ignore }
    if input.availableRootReplyIds.contains(input.rootReplyId) {
        return .openRootReply(rootReplyId: input.rootReplyId, targetReplyId: input.targetReplyId)
    }
    if input.repliesLoading { return .waitForReplies }
    if input.routeFallbackAvailable {
        return .fallbackRoute(rootReplyId: input.rootReplyId, targetReplyId: input.targetReplyId)
    }
    return .ignore
}