import Foundation

/// 上游 VideoComposerViewModel.kt 的 Swift 对照：视频评论/弹幕草稿状态、主体绑定与发送事件。
struct VideoComposerUiState: Equatable {
    var subject: VideoSubjectSnapshot? = nil
    var commentDraft: String = ""
    var danmakuDraft: String = ""
    var isSendingComment: Bool = false
    var isSendingDanmaku: Bool = false
    var commentDialogVisible: Bool = false
    var danmakuDialogVisible: Bool = false
}

enum VideoComposerEvent: Equatable {
    case commentSent, danmakuSent
}

final class VideoComposerViewModel {
    private(set) var uiState: VideoComposerUiState = VideoComposerUiState()
    private(set) var events: [VideoComposerEvent] = []

    private static func shouldRebindVideoDomain(previous: VideoSubjectSnapshot?, next: VideoSubjectSnapshot) -> Bool {
        guard let previous = previous else { return true }
        return previous.bvid != next.bvid || previous.cid != next.cid || previous.aid != next.aid
    }

    func bindSubject(_ subject: VideoSubjectSnapshot) {
        if !VideoComposerViewModel.shouldRebindVideoDomain(previous: uiState.subject, next: subject) { return }
        uiState = VideoComposerUiState(subject: subject)
    }

    func updateCommentDraft(_ text: String) { uiState.commentDraft = text }
    func updateDanmakuDraft(_ text: String) { uiState.danmakuDraft = text }
    func notifyCommentSent() { events.append(.commentSent) }
    func notifyDanmakuSent() { events.append(.danmakuSent) }
}