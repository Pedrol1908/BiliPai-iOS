import Foundation

/// 上游 home/components/cards/VideoRecommendationBadge.kt 的 Swift 对照：视频卡内联强调标签（浅底色圆角、单行省略、最大宽度限制；统一「xx点赞/推荐理由」与「已关注」形态）。
struct VideoInlineAccentBadgeSpec: Equatable {
    var text: String
    var maxWidthDp: Float
    var cornerRadiusDp: Float
    var maxLines: Int = 1
    var truncationMode: String = "tail"
    var containerLevel: String = "Card"
    var usesAccentContainerBackground: Bool = true
}

func resolveVideoInlineAccentBadgeSpec(text: String, maxWidthDp: Float = 96, cornerRadiusDp: Float = 6) -> VideoInlineAccentBadgeSpec? {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.isEmpty { return nil }
    return VideoInlineAccentBadgeSpec(text: trimmed, maxWidthDp: max(maxWidthDp, 0), cornerRadiusDp: max(cornerRadiusDp, 0))
}

func shouldShowVideoRecommendationBadge(reason: String?) -> Bool {
    !(reason?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
}