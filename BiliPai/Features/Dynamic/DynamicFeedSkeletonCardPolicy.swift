import Foundation

/// 上游 dynamic/components/DynamicFeedSkeletonCard.kt 的 Swift 对照：动态首屏骨架卡（固定 6 张、扫光渐变、头像圆/昵称条/正文行/媒体区结构规格）。
let DYNAMIC_FEED_SKELETON_ITEM_COUNT = 6

struct DynamicFeedSkeletonCardSpec: Equatable {
    var itemCount: Int = DYNAMIC_FEED_SKELETON_ITEM_COUNT
    var avatarDiameterDp: Float = 40
    var nameBarWidthDp: Float = 96
    var textLineCount: Int = 3
    var mediaAspectRatio: Float = 16.0 / 9.0
    var usesShimmerSweep: Bool = true
    var usesTwoColumnWaterfall: Bool = false
}

func resolveDynamicFeedSkeletonCardSpec(columns: Int) -> DynamicFeedSkeletonCardSpec {
    var spec = DynamicFeedSkeletonCardSpec()
    spec.usesTwoColumnWaterfall = columns >= 2
    if spec.usesTwoColumnWaterfall { spec.itemCount = DYNAMIC_FEED_SKELETON_ITEM_COUNT }
    return spec
}

func shouldRenderDynamicFeedSkeleton(isFirstLoad: Bool, itemCount: Int) -> Bool { isFirstLoad && itemCount == 0 }