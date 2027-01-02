import Foundation

/// 上游 video/ui/overlay/PortraitSubtitleOverlay.kt 的 Swift 对照：竖屏字幕浮层（控件可见 88dp / 评论展开 36dp / 默认 40dp 底部内边距、轨可用与归属页判定）。
func resolvePortraitSubtitleBottomPaddingDp(controlsVisible: Bool, commentExpansionProgress: Float = 0) -> Int {
    if commentExpansionProgress > 0.35 { return 36 }
    return controlsVisible ? 88 : 40
}

func shouldShowPortraitSubtitleChip(featureEnabled: Bool, trackAvailable: Bool) -> Bool {
    featureEnabled && trackAvailable
}

func resolvePortraitSubtitleBelongsToPage(ownerBvid: String?, ownerCid: Int64?, infoBvid: String?, infoCid: Int64?, pageBvid: String, pageCid: Int64) -> Bool {
    guard let ownerBvid = ownerBvid, let ownerCid = ownerCid, let infoBvid = infoBvid, let infoCid = infoCid else { return false }
    if pageCid <= 0 || pageBvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return false }
    return ownerBvid == pageBvid && ownerCid == pageCid && infoBvid == pageBvid && infoCid == pageCid
}

struct PortraitSubtitleOverlaySpec: Equatable {
    var bottomPaddingDp: Int
    var showsChip: Bool
    var belongsToPage: Bool
    var shouldKeepMounted: Bool
}

func resolvePortraitSubtitleOverlaySpec(controlsVisible: Bool, commentExpansionProgress: Float, featureEnabled: Bool, trackAvailable: Bool, belongsToPage: Bool) -> PortraitSubtitleOverlaySpec {
    PortraitSubtitleOverlaySpec(bottomPaddingDp: resolvePortraitSubtitleBottomPaddingDp(controlsVisible: controlsVisible, commentExpansionProgress: commentExpansionProgress), showsChip: shouldShowPortraitSubtitleChip(featureEnabled: featureEnabled, trackAvailable: trackAvailable), belongsToPage: belongsToPage, shouldKeepMounted: belongsToPage && featureEnabled)
}