import Foundation

/// 上游 video/screen/VideoDetailStateHolderSections.kt 的 Swift 对照：详情状态宿主分段（手机自动旋转副作用门控、横屏评论面板、平板双栏与错误重试内容可见性）。
struct VideoDetailStateHolderSectionsSpec: Equatable {
    var autoRotateEffectsEnabled: Bool
    var landscapeCommentPanelVisible: Bool
    var tabletLayoutActive: Bool
    var showsErrorContent: Bool
    var canRetryFromError: Bool
}

func resolveVideoDetailStateHolderSectionsSpec(isPortrait: Bool, isFullscreen: Bool, isLandscape: Bool, isTabletLayout: Bool, errorMessage: String?, isLoading: Bool) -> VideoDetailStateHolderSectionsSpec {
    let error = errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return VideoDetailStateHolderSectionsSpec(autoRotateEffectsEnabled: isPortrait && !isFullscreen, landscapeCommentPanelVisible: isLandscape, tabletLayoutActive: isTabletLayout, showsErrorContent: !isLoading && !error.isEmpty, canRetryFromError: !isLoading && !error.isEmpty)
}