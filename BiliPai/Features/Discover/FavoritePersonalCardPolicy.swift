import Foundation

/// 上游 list/FavoritePersonalCard.kt 的 Swift 对照：收藏个人卡片（封面/UP 徽标/标题、移除关闭按钮、共享转场与跨页状态）。
struct FavoritePersonalCardSpec: Equatable {
    var folderId: Int64
    var title: String
    var coverUrl: String?
    var showsUpBadge: Bool
    var canRemove: Bool
    var usesSharedTransition: Bool
    var isPlaying: Bool
}

func resolveFavoritePersonalCardSpec(folderId: Int64, title: String, coverUrl: String?, showsUpBadge: Bool, isPlaying: Bool, editable: Bool) -> FavoritePersonalCardSpec {
    let url = coverUrl?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return FavoritePersonalCardSpec(folderId: folderId, title: title, coverUrl: url.isEmpty ? nil : url, showsUpBadge: showsUpBadge, canRemove: editable && folderId > 0, usesSharedTransition: true, isPlaying: isPlaying)
}

func shouldConfirmFavoritePersonalCardRemoval() -> Bool { true }