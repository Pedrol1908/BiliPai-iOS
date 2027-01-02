import Foundation

/// 上游 video/screen/LargeScreenVideoLayoutPolicy.kt 的 Swift 对照：大屏横屏/分栏/三栏/近方形布局几何与评论栏宽度预设。
let LARGE_SCREEN_VIDEO_LANDSCAPE_RATIO: Float = 1.2
let LARGE_SCREEN_VIDEO_ASPECT_16_9: Float = 16.0 / 9.0
let PHONE_DETAIL_VIDEO_ASPECT_RATIO: Float = 16.0 / 9.0
let LARGE_SCREEN_VIDEO_MIN_SIDE_PANE_DP: Float = 280
let LARGE_SCREEN_VIDEO_MAX_SIDE_PANE_DP: Float = 425
let LARGE_SCREEN_VIDEO_SIDE_PANE_BREAKPOINT_DP: Float = 560
let LARGE_SCREEN_VIDEO_MIN_DUAL_PANE_WIDTH_DP: Float = 600
let LARGE_SCREEN_VIDEO_MIN_PLAYER_WIDTH_DP: Float = 300
let LARGE_SCREEN_VIDEO_MIN_INTRO_BELOW_HEIGHT_DP: Float = 96
let PHONE_INLINE_MAX_PLAYER_HEIGHT_FRACTION: Float = 0.58
let PHONE_INLINE_MIN_DETAIL_HEIGHT_DP: Float = 280
let LARGE_SCREEN_VIDEO_SQUARE_MIN_HEIGHT_FRACTION: Float = 0.39
let LARGE_SCREEN_VIDEO_SQUARE_PLAYER_HEIGHT_FRACTION: Float = 0.4
let LARGE_SCREEN_VIDEO_SQUARE_MAX_PLAYER_HEIGHT_FRACTION: Float = 0.58
let FOLDABLE_COVER_COMPACT_PLAYER_HEIGHT_FRACTION: Float = 0.5
let FOLDABLE_COVER_COLLAPSED_PLAYER_HEIGHT_FRACTION: Float = 0.25
let FOLDABLE_COVER_COMPACT_HEIGHT_MAX_DP: Float = 480

enum LargeScreenVideoLayoutMode: String, Equatable {
    case phone = "Phone", landscape = "Landscape", split = "Split", verticalThreePane = "VerticalThreePane", almostSquare = "AlmostSquare"
}

struct LargeScreenVideoMetrics: Equatable {
    var mode: LargeScreenVideoLayoutMode
    var playerWidthDp: Float
    var playerHeightDp: Float
    var sidePaneWidthDp: Float
    var introBelowPlayer: Bool
}

enum TabletCommentPanelWidthPreset: String, CaseIterable, Equatable {
    case compact = "COMPACT", standard = "STANDARD", wide = "WIDE"
    func scaleWidth(_ base: Float) -> Float {
        switch self { case .compact: return base * 0.85; case .standard: return base; case .wide: return base * 1.15 }
    }
}

func resolvePhoneInlineMaxPlayerHeightDp(windowHeightDp: Float) -> Float {
    if windowHeightDp <= 0 { return Float.infinity }
    let maxByRatio = windowHeightDp * PHONE_INLINE_MAX_PLAYER_HEIGHT_FRACTION
    let maxByMinDetail = max(windowHeightDp - PHONE_INLINE_MIN_DETAIL_HEIGHT_DP, windowHeightDp * FOLDABLE_COVER_COMPACT_PLAYER_HEIGHT_FRACTION)
    return min(maxByRatio, maxByMinDetail)
}

func resolvePhoneInlineVideoViewportHeightDp(windowWidthDp: Float, windowHeightDp: Float, isFoldableCoverWindow: Bool, videoAspectRatio: Float = PHONE_DETAIL_VIDEO_ASPECT_RATIO) -> Float {
    let aspectHeight = max(windowWidthDp, 0) / max(videoAspectRatio, 0.01)
    if windowHeightDp <= 0 { return aspectHeight }
    if isFoldableCoverWindow && windowHeightDp < FOLDABLE_COVER_COMPACT_HEIGHT_MAX_DP {
        return min(aspectHeight, windowHeightDp * FOLDABLE_COVER_COMPACT_PLAYER_HEIGHT_FRACTION)
    }
    return min(aspectHeight, resolvePhoneInlineMaxPlayerHeightDp(windowHeightDp: windowHeightDp))
}

struct VideoDimensionInput: Equatable {
    var width: Int = 0
    var height: Int = 0
    var rotate: Int = 0
}

/// 横向视频的内联外框随当前分 P 增高；竖向与超宽视频保留 16:9。
func resolvePhoneInlineVideoAspectRatio(pages: [VideoDimensionInput], topDimension: VideoDimensionInput?, topCid: Int64, infoBvid: String?, currentBvid: String, infoCid: Int64, targetCid: Int64) -> Float {
    if infoBvid == nil || infoBvid != currentBvid { return PHONE_DETAIL_VIDEO_ASPECT_RATIO }
    let cid = targetCid > 0 ? targetCid : infoCid
    let pageDimension = pages.first { $0.width > 0 || $0.height > 0 }
    var dimension: VideoDimensionInput? = pageDimension
    if dimension == nil, let top = topDimension {
        if pages.isEmpty { dimension = cid == infoCid ? top : nil }
        else { dimension = top }
    }
    guard let dim = dimension, dim.width > 0, dim.height > 0 else { return PHONE_DETAIL_VIDEO_ASPECT_RATIO }
    let rotation = ((dim.rotate % 360) + 360) % 360
    let swap = rotation == 90 || rotation == 270
    let width = swap ? dim.height : dim.width
    let height = swap ? dim.width : dim.height
    let ratio = Float(width) / Float(height)
    return (ratio >= 1 && ratio <= PHONE_DETAIL_VIDEO_ASPECT_RATIO) ? ratio : PHONE_DETAIL_VIDEO_ASPECT_RATIO
}

func shouldUseLargeScreenVideoLayout(windowWidthDp: Float, windowHeightDp: Float, horizontalAdaptationEnabled: Bool, isFoldableCoverWindow: Bool = false) -> Bool {
    if !horizontalAdaptationEnabled || isFoldableCoverWindow || windowWidthDp <= 0 || windowHeightDp <= 0 { return false }
    if windowWidthDp < LARGE_SCREEN_VIDEO_MIN_DUAL_PANE_WIDTH_DP { return false }
    if windowWidthDp / windowHeightDp >= LARGE_SCREEN_VIDEO_LANDSCAPE_RATIO { return true }
    let fullWidthPlayerHeight = windowWidthDp / LARGE_SCREEN_VIDEO_ASPECT_16_9
    return fullWidthPlayerHeight >= LARGE_SCREEN_VIDEO_SQUARE_MIN_HEIGHT_FRACTION * windowHeightDp
}

func shouldUseDedicatedCollectionColumn(availableWidthDp: Float, hasCollection: Bool) -> Bool {
    if !hasCollection || availableWidthDp <= 0 { return false }
    return availableWidthDp / 3 >= LARGE_SCREEN_VIDEO_MIN_SIDE_PANE_DP
}

func resolveLargeScreenLandscapePlayerWidthDp(windowWidthDp: Float, windowHeightDp: Float) -> Float {
    var width = min(max(windowHeightDp / windowWidthDp * 1.08, 0.5), 0.7) * windowWidthDp
    if windowWidthDp >= LARGE_SCREEN_VIDEO_SIDE_PANE_BREAKPOINT_DP {
        let side = min(max(windowWidthDp - width, LARGE_SCREEN_VIDEO_MIN_SIDE_PANE_DP), LARGE_SCREEN_VIDEO_MAX_SIDE_PANE_DP)
        width = windowWidthDp - side
    }
    return width
}

func resolveLargeScreenCommentPaneWidthDp(standardWidthDp: Float, availableWidthDp: Float, preset: TabletCommentPanelWidthPreset, minOppositePaneWidthDp: Float = LARGE_SCREEN_VIDEO_MIN_SIDE_PANE_DP) -> Float {
    let minSidePaneWidth = min(standardWidthDp, preset.scaleWidth(LARGE_SCREEN_VIDEO_MIN_SIDE_PANE_DP))
    let maxSidePaneWidth = max(minSidePaneWidth, availableWidthDp - minOppositePaneWidthDp)
    return min(max(preset.scaleWidth(standardWidthDp), minSidePaneWidth), maxSidePaneWidth)
}

private func resolveStandardLargeScreenVideoMetrics(windowWidthDp: Float, windowHeightDp: Float, isVerticalVideo: Bool, enableVerticalExpand: Bool) -> LargeScreenVideoMetrics {
    if windowWidthDp <= 0 || windowHeightDp <= 0 || windowWidthDp < LARGE_SCREEN_VIDEO_MIN_DUAL_PANE_WIDTH_DP {
        return LargeScreenVideoMetrics(mode: .phone, playerWidthDp: windowWidthDp, playerHeightDp: resolvePhoneInlineVideoViewportHeightDp(windowWidthDp: windowWidthDp, windowHeightDp: windowHeightDp, isFoldableCoverWindow: false), sidePaneWidthDp: 0, introBelowPlayer: true)
    }
    let landscape = windowWidthDp / windowHeightDp >= LARGE_SCREEN_VIDEO_LANDSCAPE_RATIO
    if enableVerticalExpand && isVerticalVideo {
        let stagePlayerWidth = windowHeightDp / LARGE_SCREEN_VIDEO_ASPECT_16_9
        let remainingWidth = windowWidthDp - stagePlayerWidth
        if remainingWidth / 2 >= LARGE_SCREEN_VIDEO_MIN_SIDE_PANE_DP {
            return LargeScreenVideoMetrics(mode: .verticalThreePane, playerWidthDp: stagePlayerWidth, playerHeightDp: windowHeightDp, sidePaneWidthDp: remainingWidth / 2, introBelowPlayer: false)
        }
        if remainingWidth >= LARGE_SCREEN_VIDEO_MIN_SIDE_PANE_DP {
            return LargeScreenVideoMetrics(mode: .split, playerWidthDp: stagePlayerWidth, playerHeightDp: windowHeightDp, sidePaneWidthDp: remainingWidth, introBelowPlayer: false)
        }
    }
    if landscape {
        let playerWidth = resolveLargeScreenLandscapePlayerWidthDp(windowWidthDp: windowWidthDp, windowHeightDp: windowHeightDp)
        let playerHeight = playerWidth / LARGE_SCREEN_VIDEO_ASPECT_16_9
        let introBelow = windowHeightDp - playerHeight >= LARGE_SCREEN_VIDEO_MIN_INTRO_BELOW_HEIGHT_DP
        return LargeScreenVideoMetrics(mode: introBelow ? .landscape : .split, playerWidthDp: playerWidth, playerHeightDp: min(playerHeight, windowHeightDp), sidePaneWidthDp: max(windowWidthDp - playerWidth, 0), introBelowPlayer: introBelow)
    }
    let playerHeight = windowWidthDp / LARGE_SCREEN_VIDEO_ASPECT_16_9
    if playerHeight >= LARGE_SCREEN_VIDEO_SQUARE_MIN_HEIGHT_FRACTION * windowHeightDp {
        let height = min(max(windowHeightDp * LARGE_SCREEN_VIDEO_SQUARE_PLAYER_HEIGHT_FRACTION, 0), windowHeightDp * LARGE_SCREEN_VIDEO_SQUARE_MAX_PLAYER_HEIGHT_FRACTION)
        return LargeScreenVideoMetrics(mode: .almostSquare, playerWidthDp: windowWidthDp, playerHeightDp: height, sidePaneWidthDp: 0, introBelowPlayer: false)
    }
    return LargeScreenVideoMetrics(mode: .phone, playerWidthDp: windowWidthDp, playerHeightDp: resolvePhoneInlineVideoViewportHeightDp(windowWidthDp: windowWidthDp, windowHeightDp: windowHeightDp, isFoldableCoverWindow: false), sidePaneWidthDp: 0, introBelowPlayer: true)
}

func resolveLargeScreenVideoMetrics(windowWidthDp: Float, windowHeightDp: Float, isVerticalVideo: Bool, enableVerticalExpand: Bool = false, commentWidthPreset: TabletCommentPanelWidthPreset = .standard) -> LargeScreenVideoMetrics {
    let base = resolveStandardLargeScreenVideoMetrics(windowWidthDp: windowWidthDp, windowHeightDp: windowHeightDp, isVerticalVideo: isVerticalVideo, enableVerticalExpand: enableVerticalExpand)
    if base.mode == .phone { return base }
    if base.mode == .almostSquare || base.mode == .verticalThreePane {
        let sideSpace = base.mode == .almostSquare ? windowWidthDp : windowWidthDp - base.playerWidthDp
        let sideWidth = resolveLargeScreenCommentPaneWidthDp(standardWidthDp: sideSpace / 2, availableWidthDp: sideSpace, preset: commentWidthPreset, minOppositePaneWidthDp: LARGE_SCREEN_VIDEO_MIN_SIDE_PANE_DP)
        var copy = base; copy.sidePaneWidthDp = sideWidth; return copy
    }
    if commentWidthPreset == .standard { return base }
    let sideWidth = resolveLargeScreenCommentPaneWidthDp(standardWidthDp: base.sidePaneWidthDp, availableWidthDp: windowWidthDp, preset: commentWidthPreset, minOppositePaneWidthDp: min(base.playerWidthDp, LARGE_SCREEN_VIDEO_MIN_PLAYER_WIDTH_DP))
    let playerWidth = windowWidthDp - sideWidth
    let playerAspect = (isVerticalVideo && base.mode == .split) ? 1 / LARGE_SCREEN_VIDEO_ASPECT_16_9 : LARGE_SCREEN_VIDEO_ASPECT_16_9
    let playerHeight = playerWidth / playerAspect
    let introBelow = base.introBelowPlayer && windowHeightDp - playerHeight >= LARGE_SCREEN_VIDEO_MIN_INTRO_BELOW_HEIGHT_DP
    var copy = base
    copy.mode = introBelow ? .landscape : .split
    copy.playerWidthDp = playerWidth
    copy.playerHeightDp = min(playerHeight, windowHeightDp)
    copy.sidePaneWidthDp = sideWidth
    copy.introBelowPlayer = introBelow
    return copy
}