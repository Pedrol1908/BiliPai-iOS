import Foundation

/// 上游 profile/ProfileLoadingSkeleton.kt 的 Swift 对照：个人页加载骨架（状态栏/导航栏内边距、头像圆、昵称条、标签行与投稿网格占位）。
struct ProfileLoadingSkeletonSpec: Equatable {
    var appliesStatusBarPadding: Bool = true
    var appliesNavigationBarPadding: Bool = true
    var avatarDiameterDp: Float = 72
    var nameBarWidthDp: Float = 120
    var tabCount: Int = 4
    var gridItemCount: Int
    var usesStaticBlocks: Bool = true
}

func resolveProfileLoadingSkeletonSpec(columns: Int, viewportHeightDp: Float) -> ProfileLoadingSkeletonSpec {
    let c = max(columns, 1)
    let rows = max(Int(viewportHeightDp / 180), 1) + 1
    return ProfileLoadingSkeletonSpec(gridItemCount: c * rows)
}

func shouldShowProfileSkeleton(isLoading: Bool, hasProfile: Bool) -> Bool { isLoading && !hasProfile }