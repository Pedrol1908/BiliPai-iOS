import Foundation

/// 上游 dynamic/components/DynamicCommentEntryBar.kt 的 Swift 对照：动态评论入口栏（点赞/收藏/分享计数与激活态、评论输入提示、禁评与写权门控）。
struct DynamicCommentEntryBarSpec: Equatable {
    var liked: Bool
    var favorited: Bool
    var likeCountText: String?
    var favoriteCountText: String?
    var shareCountText: String?
    var canComment: Bool
    var placeholderText: String
}

func resolveDynamicCommentEntryBarSpec(liked: Bool, favorited: Bool, likeCount: Int, favoriteCount: Int, shareCount: Int, canComment: Bool, commentCount: Int) -> DynamicCommentEntryBarSpec {
    let placeholder = canComment ? (commentCount > 0 ? "共 \(commentCount) 条评论" : "说点什么...") : "当前无法评论"
    return DynamicCommentEntryBarSpec(liked: liked, favorited: favorited, likeCountText: formatDynamicEntryCount(likeCount), favoriteCountText: formatDynamicEntryCount(favoriteCount), shareCountText: formatDynamicEntryCount(shareCount), canComment: canComment, placeholderText: placeholder)
}

func formatDynamicEntryCount(_ count: Int) -> String? {
    if count <= 0 { return nil }
    if count >= 10000 { return String(format: "%.1f万", Double(count) / 10000).replacingOccurrences(of: ".0万", with: "万") }
    return "\(count)"
}