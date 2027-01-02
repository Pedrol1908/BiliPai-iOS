import Foundation

/// 上游 list/FavoritePersonalCardSkeleton.kt 的 Swift 对照：收藏个人卡片骨架复用真实卡片壳/封面宽度/排版；占位文字绘制为 65% 高度的骨架块。
struct FavoritePersonalCardSkeletonSpec: Equatable {
    var stacked: Bool
    var horizontalCoverMaxWidthDp: Float
    var cardEnabled: Bool = false
    var placeholderHeightFraction: Float = 0.65
    var placeholderText: [String] = []
}

func resolveFavoritePersonalCardSkeletonSpec(stacked: Bool, coverMaxWidthDp: Float, placeholders: [String]) -> FavoritePersonalCardSkeletonSpec {
    FavoritePersonalCardSkeletonSpec(stacked: stacked, horizontalCoverMaxWidthDp: max(coverMaxWidthDp, 0), placeholderText: placeholders)
}

func resolveFavoritePersonalSkeletonPlaceholderHeight(_ height: Float) -> Float { max(height, 0) * 0.65 }

func shouldFavoritePersonalSkeletonBeClickable() -> Bool { false }