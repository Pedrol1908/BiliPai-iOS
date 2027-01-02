import Foundation

/// 上游 home/subscription/ArticleNoteEditorSheet.kt 的 Swift 对照：文章笔记编辑面板（草稿文本、撤销/重做栈、AI 助手、删除确认、保存门控与 IME 内边距）。
struct ArticleNoteEditorSheetSpec: Equatable {
    var visible: Bool
    var text: String
    var canUndo: Bool
    var canRedo: Bool
    var canSave: Bool
    var canDelete: Bool
    var showsAiAssist: Bool = true
    var appliesImePadding: Bool = true
    var maxLength: Int = 5000
}

func resolveArticleNoteEditorSheetSpec(visible: Bool, text: String, originalText: String, undoCount: Int, redoCount: Int, hasExistingNote: Bool) -> ArticleNoteEditorSheetSpec {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    return ArticleNoteEditorSheetSpec(visible: visible, text: text, canUndo: undoCount > 0, canRedo: redoCount > 0, canSave: trimmed.count <= 5000 && trimmed != originalText.trimmingCharacters(in: .whitespacesAndNewlines), canDelete: hasExistingNote)
}

func shouldConfirmArticleNoteDelete() -> Bool { true }