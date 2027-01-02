import Foundation

/// 上游 video/screen/VideoDetailScreen.kt 的 Swift 对照：视频详情路由契约（全部路由参数默认值、已挂载 StateHolder 记忆后同一宿主切视频复用而非卸载、入场复用判定 hasMountedStateHolder || shouldReuseMiniPlayerAtEntry(活跃/同 bvid/同 cid/播放器非空)、准备播放器跳过条件、准备门控 isVisible || isPlaybackSessionActive、横屏适配受应用方向策略约束、入场占位展示条件与全屏判定 startInFullscreen || isInPip 或 非抑制竖屏自动进入 且 路由竖屏提示成立、方向所有权 isVisible && !keepLoadedContentForBackPreview）。
struct VideoDetailRouteParamsSpec: Equatable {
    var bvid: String = ""
    var cid: Int64 = 0
    var coverUrl: String = ""
    var title: String = ""
    var startInFullscreen: Bool = false
    var startAudioFromRoute: Bool = false
    var autoEnterPortraitFromRoute: Bool = false
    var initialVerticalFromRoute: Bool = false
    var directPortraitEntryFromRoute: Bool = false
    var resumePositionMsFromRoute: Int64 = 0
    var linkStartPositionMs: Int64? = nil
    var suppressPortraitAutoEnter: Bool = false
    var initialAutoPlayFromRoute: Bool? = nil
    var openCommentRootRpidFromRoute: Int64 = 0
    var openCommentTargetRpidFromRoute: Int64 = 0
    var sourceRouteForSharedElement: String? = nil
    var keepLoadedContentForBackPreview: Bool = false
    var bindLivePlayerForBackPreview: Bool = false
    var predictiveBackCancelRecoveryGeneration: Int = 0
    var isReturningFromDetail: Bool = false
    var isQuickReturningFromDetail: Bool = false
    var transitionEnabled: Bool = false
    var transitionEnterDurationMillis: Int = 320
    var isInPipMode: Bool = false
    var isVisible: Bool = true
}

func resolveVideoDetailBindLivePlayerSpec(keepLoadedContentForBackPreview: Bool, bindLivePlayerForBackPreview: Bool = false) -> Bool {
    keepLoadedContentForBackPreview || bindLivePlayerForBackPreview
}

func resolveVideoDetailSessionActiveSpec(isVisible: Bool, isPlaybackSessionActive: Bool?) -> Bool {
    isPlaybackSessionActive ?? isVisible
}

func resolveVideoDetailOrientationOwnerSpec(isVisible: Bool, keepLoadedContentForBackPreview: Bool) -> Bool {
    isVisible && !keepLoadedContentForBackPreview
}

func resolveVideoDetailReuseAtEntrySpec(hasMountedStateHolder: Bool, isMiniPlayerActive: Bool, miniPlayerBvid: String, miniPlayerCid: Int64, hasMiniPlayerInstance: Bool, requestBvid: String, requestCid: Int64) -> Bool {
    if hasMountedStateHolder { return true }
    return isMiniPlayerActive && hasMiniPlayerInstance && miniPlayerBvid == requestBvid && miniPlayerCid == requestCid
}

func shouldSkipVideoDetailEntryPlayerPrepareSpec(hasMountedStateHolder: Bool, reuseAtEntry: Bool) -> Bool {
    hasMountedStateHolder || reuseAtEntry
}

func canPrepareVideoDetailPlayerSpec(isVisible: Bool, isPlaybackSessionActive: Bool) -> Bool {
    isVisible || isPlaybackSessionActive
}

func shouldShowVideoDetailOpeningPreviewSpec(hasMountedStateHolder: Bool, reuseAtEntry: Bool, hasPreparedPlayer: Bool) -> Bool {
    !hasMountedStateHolder && !reuseAtEntry && !hasPreparedPlayer
}

func resolveVideoDetailPreviewFullscreenSpec(startInFullscreen: Bool, isInPipMode: Bool, suppressPortraitAutoEnter: Bool, portraitFullscreenHint: Bool) -> Bool {
    if startInFullscreen || isInPipMode { return true }
    if suppressPortraitAutoEnter { return false }
    return portraitFullscreenHint
}

func resolveVideoDetailHorizontalAdaptationSpec(horizontalAdaptationEnabled: Bool, appOrientationPolicyAllows: Bool) -> Bool {
    horizontalAdaptationEnabled && appOrientationPolicyAllows
}

func resolveVideoDetailEntryCoverClickNsSpec(sourceClickNs: Int64?, openingSeedBvid: String?, openingSeedClickNs: Int64?, requestBvid: String) -> Int64? {
    if let src = sourceClickNs { return src }
    guard let seedBvid = openingSeedBvid, seedBvid == requestBvid else { return nil }
    return openingSeedClickNs
}

func resolveVideoDetailPipEntryActionSpec(isInPipMode: Bool, isVisible: Bool) -> String {
    isInPipMode ? "pip" : (isVisible ? "inline" : "idle")
}