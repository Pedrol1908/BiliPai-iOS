import Foundation

/// 上游 video/note/VideoNoteEditorStatePolicy.kt 的 Swift 对照：视频笔记草稿未保存判定、主操作文案、纯函数式追加与可辨认撤销。
enum VideoNoteLoadStatus: Equatable {
    case idle, loading, ready, failed
}

struct VideoNoteUiState: Equatable {
    var editorVisible: Bool = false
    var editorDocument: VideoNoteEditorDocument = VideoNoteEditorDocument(title: "", blocks: [])
    var privateNoteDocument: VideoNoteEditorDocument? = nil
    var privateNoteId: String? = nil
    var privateNoteTitle: String = ""
    var privateNoteSummary: String = ""
    var hasLocalDraftEdit: Bool = false
    var editorFromAiSummary: Bool = false
    var pendingAppendUndo: VideoNoteAppendUndoState? = nil
    var appliedAppendTokens: Set<Int64> = []
    var feedbackMessage: String? = nil
    var errorMessage: String? = nil
    var saving: Bool = false
    var deleting: Bool = false
    var saveResultUnverified: Bool = false
    var status: VideoNoteLoadStatus = .idle
    var forbidNoteEntrance: Bool = false
}

func hasUnsavedVideoNoteDraft(noteState: VideoNoteUiState) -> Bool {
    if noteState.hasLocalDraftEdit {
        return noteState.editorDocument != noteState.privateNoteDocument
    }
    return hasVideoNoteBodyContent(noteState.editorDocument) && noteState.editorDocument != noteState.privateNoteDocument
}

func resolveVideoNotePrimaryActionLabel(noteState: VideoNoteUiState) -> String {
    if hasUnsavedVideoNoteDraft(noteState: noteState) { return "继续编辑" }
    if noteState.privateNoteDocument != nil { return "编辑" }
    return "新建"
}

func resolveVideoNoteEditableDocument(noteState: VideoNoteUiState, defaultTitle: String) -> VideoNoteEditorDocument {
    if hasUnsavedVideoNoteDraft(noteState: noteState) {
        var copy = noteState.editorDocument
        if copy.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { copy.title = defaultTitle }
        return copy
    }
    if let privateDocument = noteState.privateNoteDocument { return privateDocument }
    return VideoNoteEditorDocument(title: defaultTitle, blocks: [VideoNoteEditorBlock.makeText("")])
}

/// 草稿追加的最新起点文档：优先未保存的本地编辑文档，其次已保存远端私有笔记，皆无返回 nil。
func resolveVideoNoteDraftBaseDocument(noteState: VideoNoteUiState) -> VideoNoteEditorDocument? {
    if hasUnsavedVideoNoteDraft(noteState: noteState) { return noteState.editorDocument }
    return noteState.privateNoteDocument
}

struct VideoNoteAppendUndoState: Equatable {
    let appendToken: Int64
    let previousDocument: VideoNoteEditorDocument
    let previousHasLocalDraftEdit: Bool
    let previousEditorFromAiSummary: Bool
    let appendedBlocks: [VideoNoteEditorBlock]
    let expectedMergedDocument: VideoNoteEditorDocument
}

enum VideoNoteAppendOutcome: Equatable {
    case appended(updatedState: VideoNoteUiState, mergedDocument: VideoNoteEditorDocument, hadExistingContent: Bool)
    case alreadyApplied
}

/// 纯函数式草稿追加：保留未保存编辑与已有标题，保证同一次 appendToken 幂等，并生成可撤销快照。
func appendBlocksToVideoNoteDraft(noteState: VideoNoteUiState, defaultTitle: String, appendedBlocks: [VideoNoteEditorBlock], appendToken: Int64, bannerText: String? = nil, markFromAiSummary: Bool = false, feedbackMessage: String? = nil) -> VideoNoteAppendOutcome {
    if noteState.appliedAppendTokens.contains(appendToken) { return .alreadyApplied }
    let baseDocument = resolveVideoNoteDraftBaseDocument(noteState: noteState)
    let previousDocument = baseDocument ?? noteState.editorDocument
    let hasBaseBody = baseDocument != nil && hasVideoNoteBodyContent(baseDocument!)
    let resolvedTitle: String
    if let baseTitle = baseDocument?.title, !baseTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
        resolvedTitle = baseTitle
    } else if !defaultTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
        resolvedTitle = defaultTitle
    } else {
        resolvedTitle = "视频笔记"
    }
    var actualAppendedBlocks: [VideoNoteEditorBlock] = []
    if hasBaseBody, let bannerText = bannerText, !bannerText.isEmpty {
        actualAppendedBlocks.append(VideoNoteEditorBlock.makeText(bannerText, bold: true, highlight: true))
    }
    actualAppendedBlocks.append(contentsOf: appendedBlocks)
    let mergedBlocks = hasBaseBody ? (baseDocument!.blocks + actualAppendedBlocks) : actualAppendedBlocks
    let mergedDocument = VideoNoteEditorDocument(title: resolvedTitle, blocks: mergedBlocks)
    let undoState = VideoNoteAppendUndoState(
        appendToken: appendToken,
        previousDocument: previousDocument,
        previousHasLocalDraftEdit: noteState.hasLocalDraftEdit || hasUnsavedVideoNoteDraft(noteState: noteState),
        previousEditorFromAiSummary: noteState.editorFromAiSummary,
        appendedBlocks: actualAppendedBlocks,
        expectedMergedDocument: mergedDocument
    )
    var updated = noteState
    updated.editorVisible = true
    updated.editorDocument = mergedDocument
    updated.hasLocalDraftEdit = mergedDocument != noteState.privateNoteDocument
    updated.editorFromAiSummary = markFromAiSummary || noteState.editorFromAiSummary
    updated.pendingAppendUndo = undoState
    updated.appliedAppendTokens.insert(appendToken)
    updated.feedbackMessage = feedbackMessage
    updated.errorMessage = nil
    return .appended(updatedState: updated, mergedDocument: mergedDocument, hadExistingContent: hasBaseBody || baseDocument != nil)
}

enum VideoNoteUndoOutcome: Equatable {
    case restored(VideoNoteUiState)
    case nothingToUndo
    case notRecognizable
}

/// 撤销最近一次草稿追加：只影响仍可辨认的本次追加块，保留原笔记与之前的未保存编辑。
func undoLastVideoNoteAppend(noteState: VideoNoteUiState, restoredFeedback: String? = "已撤销本次草稿追加，保留原有内容（未向 B 站提交）。") -> VideoNoteUndoOutcome {
    guard let undo = noteState.pendingAppendUndo else { return .nothingToUndo }
    let current = noteState.editorDocument
    if current == undo.expectedMergedDocument {
        var restored = noteState
        restored.editorDocument = undo.previousDocument
        restored.hasLocalDraftEdit = undo.previousHasLocalDraftEdit && undo.previousDocument != noteState.privateNoteDocument
        restored.editorFromAiSummary = undo.previousEditorFromAiSummary
        restored.pendingAppendUndo = nil
        restored.feedbackMessage = restoredFeedback
        restored.errorMessage = nil
        return .restored(restored)
    }
    let tail = undo.appendedBlocks
    if !tail.isEmpty && current.blocks.count >= tail.count && Array(current.blocks.suffix(tail.count)) == tail {
        var restoredDocument = current
        restoredDocument.blocks = Array(current.blocks.dropLast(tail.count))
        var restored = noteState
        restored.editorDocument = restoredDocument
        restored.hasLocalDraftEdit = restoredDocument != noteState.privateNoteDocument
        restored.editorFromAiSummary = undo.previousEditorFromAiSummary
        restored.pendingAppendUndo = nil
        restored.feedbackMessage = restoredFeedback
        restored.errorMessage = nil
        return .restored(restored)
    }
    return .notRecognizable
}

func isVideoNoteSaveTimeout(_ error: Error) -> Bool {
    var current: NSError? = error as NSError
    var depth = 0
    while let ns = current, depth < 8 {
        if ns.domain == NSURLErrorDomain && ns.code == NSURLErrorTimedOut { return true }
        let reason = ns.userInfo[NSLocalizedFailureReasonErrorKey] as? String ?? ""
        let message = (ns.localizedDescription + " " + reason).lowercased()
        if message.contains("timeout") || message.contains("timed out") { return true }
        current = ns.userInfo[NSUnderlyingErrorKey] as? NSError
        depth += 1
    }
    return false
}

extension VideoNoteUiState {
    var canSubmitVideoNote: Bool {
        !saving && !deleting && !saveResultUnverified && status != .loading && !forbidNoteEntrance
    }

    func afterPrivateNoteDeleted() -> VideoNoteUiState {
        let keepDraft = hasUnsavedVideoNoteDraft(noteState: self)
        var copy = self
        copy.privateNoteId = nil
        copy.privateNoteTitle = ""
        copy.privateNoteSummary = ""
        copy.privateNoteDocument = nil
        copy.editorDocument = keepDraft ? editorDocument : VideoNoteEditorDocument(title: "", blocks: [])
        copy.hasLocalDraftEdit = keepDraft
        copy.editorFromAiSummary = keepDraft && editorFromAiSummary
        copy.pendingAppendUndo = nil
        copy.appliedAppendTokens = []
        copy.saveResultUnverified = false
        copy.deleting = false
        return copy
    }
}