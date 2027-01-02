import Foundation

/// 上游 video/ui/section/VideoSupplementSection.kt 的 Swift 对照：视频补充区（AI 总结与视频笔记入口、空态、保存中门控与错误文案）。
struct VideoSupplementActionsSpec: Equatable {
    var showsAiSummaryEntry: Bool
    var showsNoteEntry: Bool
    var noteCount: Int
}

func resolveVideoSupplementActionsSpec(showAiSummary: Bool, showNote: Bool, noteCount: Int) -> VideoSupplementActionsSpec {
    VideoSupplementActionsSpec(showsAiSummaryEntry: showAiSummary, showsNoteEntry: showNote, noteCount: max(noteCount, 0))
}

struct VideoNoteSheetSpec: Equatable {
    var noteCount: Int
    var isSaving: Bool
    var canSave: Bool
    var showsEmptyState: Bool
    var errorMessage: String?
}

func resolveVideoNoteSheetSpec(noteCount: Int, isSaving: Bool, draftText: String?, errorMessage: String?) -> VideoNoteSheetSpec {
    let draft = draftText?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let error = errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return VideoNoteSheetSpec(noteCount: max(noteCount, 0), isSaving: isSaving, canSave: !isSaving && !draft.isEmpty, showsEmptyState: noteCount <= 0, errorMessage: error.isEmpty ? nil : error)
}

func resolveVideoAiSummarySheetVisibleState(showAiSummary: Bool, hasSummary: Bool, isLoading: Bool) -> String {
    if !showAiSummary { return "HIDDEN" }
    if isLoading { return "LOADING" }
    return hasSummary ? "CONTENT" : "EMPTY"
}