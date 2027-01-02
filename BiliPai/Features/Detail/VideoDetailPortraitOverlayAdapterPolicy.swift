import Foundation

/// 上游 video/screen/VideoDetailPortraitOverlayAdapter.kt 的 Swift 对照：竖屏详情浮层适配（封面待播放层、首帧后淡出、全屏状态与暗色滤镜、覆盖层动画）。
struct VideoDetailPortraitOverlayAdapterSpec: Equatable {
    var coverVisible: Bool
    var showsOverlayChrome: Bool
    var isFullscreen: Bool
    var appliesDimFilter: Bool
    var fadesCoverOnFirstFrame: Bool = true
}

func resolveVideoDetailPortraitOverlayAdapterSpec(hasCover: Bool, videoReady: Bool, isFullscreen: Bool, controlsVisible: Bool) -> VideoDetailPortraitOverlayAdapterSpec {
    VideoDetailPortraitOverlayAdapterSpec(coverVisible: hasCover && !videoReady, showsOverlayChrome: controlsVisible && videoReady, isFullscreen: isFullscreen, appliesDimFilter: !isFullscreen)
}

func shouldAnimatePortraitOverlayTransition(componentMotionEnabled: Bool, reduceMotion: Bool) -> Bool { componentMotionEnabled && !reduceMotion }