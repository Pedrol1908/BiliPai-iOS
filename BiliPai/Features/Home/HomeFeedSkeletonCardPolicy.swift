import Foundation

/// 上游 home/HomeFeedSkeletonCard.kt 的 Swift 对照：首页信息流骨架卡（封面比例、2 行标题、紧凑元数据、横滑卡与故事样式、信息面着色容器）。
struct HomeFeedSkeletonCardSpec: Equatable {
    var horizontal: Bool
    var storyStyle: Bool
    var coverAspectRatio: Float
    var titleLineCount: Int
    var compactMetadata: Bool
    var compactStatsOnCover: Bool
    var showPublishTime: Bool
    var usesTintedInfoSurface: Bool
    var cornerRadiusDp: Float
}

func resolveHomeFeedSkeletonCardSpec(horizontal: Bool, storyStyle: Bool, coverAspectRatio: Float, titleMinLines: Int, compactMetadata: Bool, compactStatsOnCover: Bool, showPublishTime: Bool, wallpaperTintEnabled: Bool, wallpaperEffectMode: String, isDarkTheme: Bool, isDataSaverActive: Bool, cardCornerRadiusDp: Float?) -> HomeFeedSkeletonCardSpec {
    let usesHorizontal = horizontal && !storyStyle
    let tinted = (wallpaperTintEnabled && wallpaperEffectMode != "NONE") || isDarkTheme
    let corner = storyStyle ? 20 : (cardCornerRadiusDp.map { max($0, 0) } ?? 12)
    return HomeFeedSkeletonCardSpec(horizontal: usesHorizontal, storyStyle: storyStyle, coverAspectRatio: coverAspectRatio > 0 ? coverAspectRatio : 16.0 / 9.0, titleLineCount: max(titleMinLines, 1), compactMetadata: compactMetadata, compactStatsOnCover: compactStatsOnCover && !storyStyle, showPublishTime: showPublishTime, usesTintedInfoSurface: tinted && !isDataSaverActive, cornerRadiusDp: corner)
}

func shouldAnimateHomeFeedSkeleton(reduceMotion: Bool, dataSaverActive: Bool) -> Bool { !reduceMotion && !dataSaverActive }