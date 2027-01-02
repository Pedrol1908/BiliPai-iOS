import Foundation

/// 上游 space/SpaceLoadingSkeleton.kt 的 Swift 对照：空间主页加载骨架（头部比例、头像占位、投稿网格条数与身份锚点对齐）。
struct SpaceLoadingSkeletonSpec: Equatable {
    var headerAspectRatio: Float = 16.0 / 9.0
    var avatarDiameterDp: Float = 64
    var gridItemCount: Int = 8
    var columns: Int
    var alignsIdentityAnchor: Bool = true
    var usesStaticBlocks: Bool = true
}

func resolveSpaceLoadingSkeletonSpec(columns: Int, hasPeerIdentity: Bool) -> SpaceLoadingSkeletonSpec {
    let c = max(columns, 1)
    return SpaceLoadingSkeletonSpec(gridItemCount: max(c * 2, 4), columns: c, alignsIdentityAnchor: hasPeerIdentity, usesStaticBlocks: true)
}

func shouldShowSpaceSkeleton(isLoading: Bool, hasContent: Bool) -> Bool { isLoading && !hasContent }