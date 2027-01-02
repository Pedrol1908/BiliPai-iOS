import Foundation

/// 上游 video/ui/components/CommentSectionNotice.kt 的 Swift 对照：评论主体服务端提示作为列表内容项（key/固定内容类型、16/12dp 内边距、次要文字色）。
struct CommentSectionNoticeItem: Equatable {
    var key: String = "comment_section_notice"
    var contentType: String = "comment_section_notice"
    var text: String
    var horizontalPaddingDp: Int = 16
    var verticalPaddingDp: Int = 12
    var usesSecondaryText: Bool = true
    var fillMaxWidth: Bool = true
}

func resolveCommentSectionNotice(_ sectionNotice: String?) -> CommentSectionNoticeItem? {
    guard let notice = sectionNotice else { return nil }
    let trimmed = notice.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.isEmpty { return nil }
    return CommentSectionNoticeItem(text: notice)
}

func shouldDrawCommentSectionNoticeInSortBar() -> Bool { false }