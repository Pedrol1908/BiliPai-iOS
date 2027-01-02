import Foundation

/// 上游 settings/CardMotionEditor.kt 的 Swift 对照：卡片动效编辑器（一次拖动只在松手时进入历史；撤销上限 12 步；选预设与保存配置是两个独立操作）。
let CARD_MOTION_EDITOR_MAX_UNDO = 12

struct CardMotionEditorState: Equatable {
    var draft: String
    var committed: String
    var undoStack: [String] = []
    var redoStack: [String] = []
    var custom: String? = nil

    var canUndo: Bool { !undoStack.isEmpty }
    var canRedo: Bool { !redoStack.isEmpty }

    mutating func commit() {
        if draft == committed { return }
        undoStack = Array((undoStack + [committed]).suffix(CARD_MOTION_EDITOR_MAX_UNDO))
        redoStack = []
        committed = draft
    }

    mutating func undo() -> Bool {
        guard let previous = undoStack.popLast() else { return false }
        redoStack.append(committed)
        committed = previous
        draft = previous
        return true
    }

    mutating func redo() -> Bool {
        guard let next = redoStack.popLast() else { return false }
        undoStack.append(committed)
        committed = next
        draft = next
        return true
    }
}

func resolveCardMotionEditorState(initial: String, initialCustom: String?) -> CardMotionEditorState {
    CardMotionEditorState(draft: initial, committed: initial, custom: initialCustom)
}

func shouldCommitCardMotionDraftOnDragEnd() -> Bool { true }
func areCardMotionPresetSelectAndSaveConfigIndependent() -> Bool { true }