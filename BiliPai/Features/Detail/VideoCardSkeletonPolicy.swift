import Foundation

/// 上游 video/ui/components/VideoCardSkeleton.kt 的 Swift 对照：BGM 推荐骨架复用首页骨架剪影；动效门控忽略组件动效开关、关闭壁纸取色并启用省流态。
struct VideoCardSkeletonConfig: Equatable {
    var respectsComponentMotion: Bool = false
    var wallpaperTintEnabled: Bool = false
    var wallpaperEffectMode: String = "OFF"
    var isDataSaverActive: Bool = true
    var coverAspectRatio: Float
    var compactMetadata: Bool = false
    var indexIgnored: Bool = true
}

func resolveVideoCardSkeletonConfig(coverAspectRatio: Float, compactMetadata: Bool = false) -> VideoCardSkeletonConfig {
    VideoCardSkeletonConfig(coverAspectRatio: max(coverAspectRatio, 0.01), compactMetadata: compactMetadata)
}

func shouldAnimateVideoCardSkeleton(decorativeAnimationActive: Bool) -> Bool { decorativeAnimationActive }