import Foundation

/// 上游 home/components/cards/VideoCard.kt 的 Swift 对照：首页视频卡（长按菜单门控、菜单锚点偏移换算、封面缓存键三层拼装与回退哈希、元数据 6 项透明度、尾随操作内边距 10dp/个与 23 项样式默认配置）。
let VIDEO_CARD_COVER_SCRIM_ALPHAS: [Float] = [0, 0.3, 0.78]

struct VideoCardStyleConfigSpec: Equatable {
    var animationEnabled: Bool = true
    var motionTier: String = "Normal"
    var transitionEnabled: Bool = false
    var sharedElementSourceRoute: String? = nil
    var isReturningFromVideoDetail: Bool = false
    var isQuickReturningFromVideoDetail: Bool = false
    var scrollLiteModeEnabled: Bool = false
    var showPublishTime: Bool = false
    var replaceOwnerWithPublishTime: Bool = false
    var isDataSaverActive: Bool = false
    var preferLowQualityCover: Bool = false
    var glassEnabled: Bool = true
    var blurEnabled: Bool = true
    var compactStatsOnCover: Bool = false
    var showCoverGlassBadges: Bool = false
    var showInfoGlassBadges: Bool = false
    var badgeEffectMode: String = "OFF"
    var infoGlassMode: String = "OFF"
    var wallpaperTintEnabled: Bool = false
    var wallpaperEffectMode: String = "SOFT_BLUR"
    var showUpBadge: Bool? = nil
    var showUpAvatar: Bool? = nil
    var homeDurationStyle: String = "OUTSIDE_COVER"
    var coverAspectRatio: Float = 1.6
    var compactMetadata: Bool = true
    var titleMinLines: Int = 2
    var titleMaxLines: Int = 2
    var regularGridMetadata: Bool = false
    var compactCornerFooter: Bool = false
    var bottomAlignedMetadata: Bool = false
    var showOnlineCount: Bool = false
    var dismissMenuText: String = "不感兴趣"
    var singleColumn: Bool = false
    var cardWidthDp: Float? = nil
    var cardCornerRadiusDp: Int? = nil
}

struct HomeVideoCardMetadataColorsSpec: Equatable {
    let upNameAlpha: Float
    let statAlpha: Float
    let upMetaAlpha: Float
    let upBadgeTextAlpha: Float
    let upBadgeBackgroundAlpha: Float
    let publishTimeAlpha: Float
}

struct VideoCardDpOffsetSpec: Equatable {
    let x: Float
    let y: Float
}

func shouldOpenLongPressMenuSpec(hasPreviewAction: Bool, hasMenuAction: Bool) -> Bool {
    !hasPreviewAction && hasMenuAction
}

func resolveVideoCardMenuOffsetSpec(rootLeft: Float?, rootTop: Float?, anchorLeft: Float?, anchorTop: Float?, anchorBottom: Float?, pressOffsetX: Float?, pressOffsetY: Float?, density: Float) -> VideoCardDpOffsetSpec {
    guard let rLeft = rootLeft, let rTop = rootTop, let aLeft = anchorLeft, let aTop = anchorTop, let aBottom = anchorBottom, density > 0 else {
        return VideoCardDpOffsetSpec(x: 0, y: 0)
    }
    let anchorX: Float
    let anchorY: Float
    if let px = pressOffsetX, let py = pressOffsetY {
        anchorX = aLeft + px
        anchorY = aTop + py
    } else {
        anchorX = aLeft
        anchorY = aBottom
    }
    let localX = max(anchorX - rLeft, 0)
    let localY = max(anchorY - rTop, 0)
    return VideoCardDpOffsetSpec(x: localX / density, y: localY / density)
}

func resolveVideoCardCoverCacheKeySpec(bvid: String, videoId: Int64, videoCid: Int64, title: String, rawCoverUrl: String, originalPic: String, useLowQualityCover: Bool, requestSpecCacheKeySuffix: String?, sharedBaseKey: (String, Bool) -> String) -> String {
    let trimmedCoverUrl = rawCoverUrl.trimmingCharacters(in: .whitespacesAndNewlines)
    let trimmedBvid = bvid.trimmingCharacters(in: .whitespacesAndNewlines)
    let normalizedIdentity: String
    if !trimmedBvid.isEmpty {
        normalizedIdentity = trimmedBvid
    } else if !trimmedCoverUrl.isEmpty {
        normalizedIdentity = trimmedCoverUrl
    } else {
        normalizedIdentity = "fallback_\(max(videoId, 0))_\(max(videoCid, 0))_\(javaStringHashCodeSpec(title))"
    }
    let baseKey = sharedBaseKey(normalizedIdentity, useLowQualityCover)
    if let suffix = requestSpecCacheKeySuffix {
        return "\(baseKey)|\(trimmedCoverUrl)|\(suffix)"
    }
    let trimmedOriginal = originalPic.trimmingCharacters(in: .whitespacesAndNewlines)
    if !trimmedCoverUrl.isEmpty && trimmedCoverUrl != trimmedOriginal {
        return "\(baseKey)|\(trimmedCoverUrl)"
    }
    return baseKey
}

func resolveHomeVideoCardMetadataColorsSpec() -> HomeVideoCardMetadataColorsSpec {
    HomeVideoCardMetadataColorsSpec(upNameAlpha: 0.78, statAlpha: 0.74, upMetaAlpha: 0.74, upBadgeTextAlpha: 0.72, upBadgeBackgroundAlpha: 0.08, publishTimeAlpha: 0.68)
}

func resolveVideoCardMetadataTrailingPaddingDpSpec(trailingActionCount: Int) -> Float {
    trailingActionCount > 0 ? Float(10 * trailingActionCount) : 0
}