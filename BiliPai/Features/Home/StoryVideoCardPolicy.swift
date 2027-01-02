import Foundation

/// 上游 home/components/cards/StoryVideoCard.kt 的 Swift 对照：故事样式视频卡（24dp 大圆角、标题叠加封面底部、16:10 封面、紧凑元数据、标题 1..2 行与不显示发布时间等 20 项样式默认值）。
let STORY_VIDEO_CARD_CORNER_RADIUS_DP: Float = 24

struct StoryVideoCardStyleConfigSpec: Equatable {
    var animationEnabled: Bool = true
    var transitionEnabled: Bool = false
    var isReturningFromVideoDetail: Bool = false
    var isQuickReturningFromVideoDetail: Bool = false
    var scrollLiteModeEnabled: Bool = false
    var isDataSaverActive: Bool = false
    var preferLowQualityCover: Bool = false
    var showCoverGlassBadges: Bool = false
    var showInfoGlassBadges: Bool = false
    var wallpaperVisible: Bool = false
    var showUpBadge: Bool? = nil
    var showUpAvatar: Bool? = nil
    var durationStyle: String = "OUTSIDE_COVER"
    var coverAspectRatio: Float = 16.0 / 10.0
    var cardHorizontalPaddingDp: Float = 0
    var compactMetadata: Bool = true
    var titleMinLines: Int = 1
    var titleMaxLines: Int = 2
    var showPublishTime: Bool = false
    var cornerRadiusDp: Float = STORY_VIDEO_CARD_CORNER_RADIUS_DP
    var titleOverlaysCover: Bool = true
}

func resolveStoryVideoCardStyleConfigSpec(animationEnabled: Bool, transitionEnabled: Bool, isDataSaverActive: Bool, preferLowQualityCover: Bool, wallpaperVisible: Bool, coverAspectRatio: Float, compactMetadata: Bool, titleMinLines: Int, titleMaxLines: Int, showPublishTime: Bool) -> StoryVideoCardStyleConfigSpec {
    StoryVideoCardStyleConfigSpec(animationEnabled: animationEnabled, transitionEnabled: transitionEnabled, isDataSaverActive: isDataSaverActive, preferLowQualityCover: preferLowQualityCover, wallpaperVisible: wallpaperVisible, coverAspectRatio: coverAspectRatio > 0 ? coverAspectRatio : 16.0 / 10.0, compactMetadata: compactMetadata, titleMinLines: max(titleMinLines, 1), titleMaxLines: max(titleMaxLines, max(titleMinLines, 1)), showPublishTime: showPublishTime)
}