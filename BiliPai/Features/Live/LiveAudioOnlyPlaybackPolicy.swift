import Foundation

/// 上游 LiveAudioOnlyPlaybackPolicy.kt 的 Swift 对照：音频模式不绑定画面/弹幕、纹理表面选择与音轨参数。
struct LiveTrackSelectionParameters: Equatable {
    var videoTrackDisabled: Bool = false
    var maxVideoWidth: Int = 0
    var maxVideoHeight: Int = 0
}

enum LiveAudioOnlyPlaybackPolicy {
    static func shouldBindLivePlayerViewForAudioOnly(isAudioOnly: Bool) -> Bool {
        !isAudioOnly
    }

    static func shouldRenderLiveDanmakuOverlayForAudioOnly(isDanmakuEnabled: Bool, isAudioOnly: Bool) -> Bool {
        isDanmakuEnabled && !isAudioOnly
    }

    static func shouldUseTextureSurfaceForLivePlayer(hasSharedTransitionScope: Bool, hasAnimatedVisibilityScope: Bool, requiresHdrSurfaceOutput: Bool = false, preferCompatibleTextureSurface: Bool = false, hasContainerTransition: Bool = false) -> Bool {
        if requiresHdrSurfaceOutput { return false }
        return preferCompatibleTextureSurface || hasContainerTransition || (hasSharedTransitionScope && hasAnimatedVisibilityScope)
    }

    static func resolveLiveTrackSelectionParametersForAudioOnly(current: LiveTrackSelectionParameters, isAudioOnly: Bool) -> LiveTrackSelectionParameters {
        if !isAudioOnly { return current }
        var updated = current
        updated.videoTrackDisabled = true
        updated.maxVideoWidth = 0
        updated.maxVideoHeight = 0
        return updated
    }
}