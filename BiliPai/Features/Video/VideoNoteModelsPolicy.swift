import Foundation

/// 上游 video/note/VideoNoteModels.kt 的 Swift 对照：视频笔记模型（文档默认值、文本 6 样式/时间戳/引用三块、编码结果、4 加载状态、追加撤销状态、UI 状态默认值、公开预览字段与 mm:ss 时间戳格式化）。
struct VideoNoteEditorDocumentSpec: Equatable {
    var title: String = ""
    var blocks: [VideoNoteBlockSpec] = []
}

enum VideoNoteBlockSpec: Equatable {
    case text(text: String, bold: Bool = false, highlight: Bool = false, unorderedList: Bool = false, italic: Bool = false, underline: Bool = false, strikethrough: Bool = false)
    case timestamp(seconds: Int64, cid: Int64, index: Int, cidCount: Int, label: String)
    case quote(text: String)
}

struct EncodedVideoNoteContentSpec: Equatable {
    let content: String
    let tags: String
    let summary: String
    let contentLength: Int
}

enum VideoNoteLoadStatusSpec: String, Equatable, CaseIterable {
    case idle = "IDLE"
    case loading = "LOADING"
    case ready = "READY"
    case error = "ERROR"
}

struct VideoNoteAppendUndoStateSpec: Equatable {
    let appendToken: Int64
    let previousDocument: VideoNoteEditorDocumentSpec
    let previousHasLocalDraftEdit: Bool
    let previousEditorFromAiSummary: Bool
    let appendedBlocks: [VideoNoteBlockSpec]
    let expectedMergedDocument: VideoNoteEditorDocumentSpec
}

struct VideoNoteUiStateSpec: Equatable {
    var status: VideoNoteLoadStatusSpec = .idle
    var forbidNoteEntrance: Bool = false
    var privateNoteId: String? = nil
    var privateNoteTitle: String = ""
    var privateNoteSummary: String = ""
    var privateNoteDocument: VideoNoteEditorDocumentSpec? = nil
    var publicNoteCount: Int = 0
    var publicNotes: [VideoNotePublicPreviewSpec] = []
    var publicNotesLoadingMore: Bool = false
    var publicNotesEnd: Bool = false
    var editorVisible: Bool = false
    var editorDocument: VideoNoteEditorDocumentSpec = VideoNoteEditorDocumentSpec()
    var hasLocalDraftEdit: Bool = false
    var editorFromAiSummary: Bool = false
    var pendingAppendUndo: VideoNoteAppendUndoStateSpec? = nil
    var appliedAppendTokens: Set<Int64> = []
    var saveResultUnverified: Bool = false
    var saving: Bool = false
    var deleting: Bool = false
    var errorMessage: String? = nil
    var feedbackMessage: String? = nil
}

struct VideoNotePublicPreviewSpec: Equatable {
    let cvid: Int64
    let title: String
    let summary: String
    let authorName: String
    var authorMid: Int64 = 0
    var authorFace: String = ""
    var authorLevel: Int = 0
    var authorSenior: Bool = false
    var pubtime: String = ""
    let webUrl: String
    let likes: Int
}

func formatVideoNoteTimestampSpec(_ seconds: Int64) -> String {
    let safeSeconds = max(seconds, 0)
    let minutes = safeSeconds / 60
    let secondPart = safeSeconds % 60
    return String(format: "%02d:%02d", minutes, secondPart)
}