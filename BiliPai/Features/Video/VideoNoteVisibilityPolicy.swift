import Foundation

/// 上游 VideoNoteVisibilityPolicy.kt 的 Swift 对照：视频笔记加载/卡片/正文显示条件。
enum VideoNoteVisibilityPolicy {
    static func shouldLoadVideoNote(isVideoNoteEnabled: Bool, aid: Int64) -> Bool {
        isVideoNoteEnabled && aid > 0
    }

    static func shouldShowVideoNoteCard(isVideoNoteEnabled: Bool) -> Bool {
        isVideoNoteEnabled
    }

    static func shouldShowVideoNoteBody(defaultCollapsed: Bool, userExpanded: Bool) -> Bool {
        !defaultCollapsed || userExpanded
    }
}