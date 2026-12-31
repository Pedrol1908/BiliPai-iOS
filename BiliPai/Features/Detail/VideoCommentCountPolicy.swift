import Foundation

/// 上游 VideoCommentCountPolicy.kt 的 Swift 对照：服务器评论计数优先（包括 0）。
struct CommentUiState: Equatable {
    let replyCountSubject: String?
    let replyCountIsAuthoritative: Bool
    let replyCount: Int
}

enum VideoCommentCountPolicy {
    static func resolveReplyCount(state: CommentUiState, subject: String, detailCount: Int? = nil) -> Int? {
        let sameSubject = state.replyCountSubject == subject
        if sameSubject && state.replyCountIsAuthoritative { return max(state.replyCount, 0) }
        if let detailCount { return max(detailCount, 0) }
        if sameSubject { return max(state.replyCount, 0) }
        return nil
    }
}