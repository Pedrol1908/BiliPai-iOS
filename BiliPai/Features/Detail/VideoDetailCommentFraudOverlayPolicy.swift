import Foundation

/// 上游 video/screen/VideoDetailCommentFraudOverlayAdapter.kt 的 Swift 对照：外部评论发送事件转发至评论 ViewModel（aid 为空不订阅），并挂载欺诈反馈宿主。
struct ExternalCommentSentEvent: Equatable {
    var aid: Int64
    var replyId: Int64
    var senderAccount: String
}

func shouldForwardExternalCommentEvent(aid: Int64?, event: ExternalCommentSentEvent) -> Bool {
    guard let aid = aid, aid > 0 else { return false }
    return event.aid == aid
}

func shouldAttachCommentFraudFeedbackHost(isCommentSurfaceMounted: Bool) -> Bool { isCommentSurfaceMounted }