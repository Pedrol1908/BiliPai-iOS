import Foundation

/// 上游 VideoComposerDraftState.kt 的 Swift 对照：弹幕/评论草稿模型、会话草稿表更新/完成与按视频切换重置。
struct DanmakuComposerDraft: Equatable {
    var text: String = ""
    var attentionCommand: Bool = false
}

struct CommentComposerDraft: Equatable {
    var text: String = ""
    var imageUris: [String] = []
    var syncToDynamic: Bool = false
    var mentions: [CommentMention] = []

    init(text: String = "", imageUris: [String] = [], syncToDynamic: Bool = false, mentions: [CommentMention] = []) {
        self.text = text
        self.imageUris = imageUris
        self.syncToDynamic = syncToDynamic
        self.mentions = mentions
    }

    func mentionIdsFor(message: String) -> [String: Int64] {
        if mentions.isEmpty || text.trimmingCharacters(in: .whitespacesAndNewlines) != message.trimmingCharacters(in: .whitespacesAndNewlines) { return [:] }
        var result: [String: Int64] = [:]
        for mention in mentions where mention.matches(text) {
            if result[mention.name] == nil { result[mention.name] = mention.uid }
        }
        return result
    }
}

struct CommentComposerDraftState: Equatable {
    var sessionId: Int64 = 0
    var completedSessionId: Int64 = -1
    var drafts: [Int64: CommentComposerDraft] = [:]
    var revision: Int64 = 0

    func open() -> CommentComposerDraftState {
        var next = self
        next.sessionId = sessionId + 1
        return next
    }

    func reset() -> CommentComposerDraftState {
        var next = self
        next.sessionId = sessionId + 1
        next.drafts = [:]
        return next
    }

    func update(sessionId: Int64, replyRpid: Int64?, draft: CommentComposerDraft) -> CommentComposerDraftState {
        if sessionId != self.sessionId || sessionId <= completedSessionId { return self }
        let key = commentComposerDraftKey(replyRpid)
        var next = self
        if draft.text.isEmpty && draft.imageUris.isEmpty && !draft.syncToDynamic {
            next.drafts.removeValue(forKey: key)
        } else {
            next.drafts[key] = draft
        }
        next.revision = revision + 1
        return next
    }

    func complete(sessionId: Int64, replyRpid: Int64?, sentDraft: CommentComposerDraft?) -> CommentComposerDraftState {
        if sessionId > self.sessionId { return self }
        let key = commentComposerDraftKey(replyRpid)
        var next = self
        next.completedSessionId = max(completedSessionId, sessionId)
        if let sentDraft, drafts[key] == sentDraft { next.drafts.removeValue(forKey: key) }
        return next
    }
}

struct VideoComposerDraftState: Equatable {
    var videoId: String = ""
    var danmaku: DanmakuComposerDraft = DanmakuComposerDraft()
    var comments: CommentComposerDraftState = CommentComposerDraftState()

    func forVideo(videoId: String) -> VideoComposerDraftState {
        if videoId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || self.videoId == videoId { return self }
        var next = self
        next.videoId = videoId
        next.comments = comments.reset()
        return next
    }
}

func commentComposerDraftKey(_ replyRpid: Int64?) -> Int64 { replyRpid ?? 0 }