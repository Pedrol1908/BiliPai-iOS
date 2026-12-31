import Foundation

/// 上游 VideoNoteEmotionPolicy.kt 的 Swift 对照：视频笔记空态/保存反馈/冲突提示文案。
enum VideoNoteEmotionPolicy {
    static func resolveVideoNoteEmptyMessage(isLoggedIn: Bool, forbidNoteEntrance: Bool) -> String {
        if forbidNoteEntrance { return "该视频暂不支持笔记。" }
        if !isLoggedIn { return "登录后可以把这条视频的重点留成笔记。" }
        return "还没有笔记，可以边看边记下时间点。"
    }

    static func resolveVideoNoteSaveFeedback(fromAiSummary: Bool) -> String {
        fromAiSummary ? "AI 草稿已保存为视频笔记。" : "笔记已保存。"
    }

    static func resolveVideoNoteConflictMessage(hasExistingPrivateNote: Bool) -> String {
        hasExistingPrivateNote ? "这条视频已有私有笔记，AI 草稿会追加到当前笔记末尾，保存前仍可修改。" : "已根据 AI 总结生成草稿，确认后再保存到笔记。"
    }
}