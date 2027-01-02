import Foundation

/// 上游 video/ui/section/VideoNoteSection.kt 的 Swift 对照：视频笔记区（笔记文档时间戳列表 = 基础文档已有时间戳 + 待添加时间戳，标题/富文本 HTML 与时间戳共同构建文档）。
struct VideoNoteTimestampSpec: Equatable { var seconds: Int64; var cid: Int64; var index: Int }

func buildVideoNoteDocumentSpec(title: String, html: String, baseTimestamps: [VideoNoteTimestampSpec], pendingTimestamps: [VideoNoteTimestampSpec]) -> (title: String, html: String, timestamps: [VideoNoteTimestampSpec]) {
    (title, html, baseTimestamps + pendingTimestamps)
}

func resolveVideoNoteEditorDraftDirtySpec(currentText: String, savedText: String) -> Bool { currentText != savedText }