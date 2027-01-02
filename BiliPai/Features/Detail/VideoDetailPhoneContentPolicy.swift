import Foundation

/// 上游 video/screen/VideoDetailPhoneContent.kt 的 Swift 对照：手机详情正文可见性（标记共享边界/导航入场、返回预览保活、竖屏直达抑制正文但错误态保留与骨架交接显隐规则）。
struct VideoDetailPhoneVisibilitySpec: Equatable {
    let navigationOwnsContentVisibility: Bool
    let keepContentVisibleAfterBackPreview: Bool
    let showBody: Bool
}

func resolveVideoDetailPhoneVisibilitySpec(detailShellSharedBoundsEnabled: Bool, navigationOwnsEntryMotion: Bool, keepLoadedContentForBackPreview: Bool, suppressEnterFadeAfterBackPreview: Bool, suppressPhoneDetailBodyForDirectPortrait: Bool, detachSecondaryContentForReturn: Bool, isError: Bool) -> VideoDetailPhoneVisibilitySpec {
    let navigationOwns = detailShellSharedBoundsEnabled || navigationOwnsEntryMotion
    let keepVisible = keepLoadedContentForBackPreview || suppressEnterFadeAfterBackPreview
    let showBody = (!suppressPhoneDetailBodyForDirectPortrait && !detachSecondaryContentForReturn) || isError
    return VideoDetailPhoneVisibilitySpec(navigationOwnsContentVisibility: navigationOwns, keepContentVisibleAfterBackPreview: keepVisible, showBody: showBody)
}

func resolveVideoDetailPhoneSkeletonVisibilitySpec(showBody: Bool, hasDetailContent: Bool, skeletonHandoffActive: Bool, detailContentVisible: Bool, isLeaving: Bool, loadingRetryAttempt: Int) -> Bool {
    if !showBody { return false }
    if hasDetailContent {
        return skeletonHandoffActive || (!detailContentVisible && !isLeaving)
    }
    return loadingRetryAttempt == 0
}