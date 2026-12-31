import Foundation

/// 上游 MusicPlayerLayoutPolicy.kt 的 Swift 对照：音乐播放器页签/封面风格/布局选择/折叠屏分屏度量/上下陈列与封面尺寸。
let MUSIC_PLAYER_EXPANDED_WIDTH_DP = 600
let MUSIC_PLAYER_COMPACT_DOCK_BOTTOM_PADDING_DP = 70
let MUSIC_PLAYER_HINGE_CLEARANCE_DP = 16
let LARGE_SCREEN_MAX_CONTENT_WIDTH_DP = 1200

enum AppHingeOrientation: Equatable { case none, horizontal, vertical }

func resolveMusicPlayerPageTabs() -> [String] { ["封面", "歌词"] }

func resolveNextCoverStyle(_ current: MusicCoverStyle) -> MusicCoverStyle {
    switch current {
    case .appleMusicCard: return .appleMusicSquare
    case .appleMusicSquare: return .turntable
    case .turntable: return .appleMusicCard
    }
}

func resolveCoverStyleLabel(_ style: MusicCoverStyle) -> String {
    switch style {
    case .appleMusicCard: return "Apple Music 宽屏卡片"
    case .appleMusicSquare: return "Apple Music 方形专辑"
    case .turntable: return "经典黑胶唱盘"
    }
}

func resolveCoverStyleShortLabel(_ style: MusicCoverStyle) -> String {
    switch style {
    case .appleMusicCard: return "宽屏"
    case .appleMusicSquare: return "方图"
    case .turntable: return "转盘"
    }
}

enum MusicPlayerLayout: Equatable { case compactPager, compactLandscape, expandedSplit, tabletop, pipArtwork }
enum MusicPlayerLayoutPreference: Equatable { case auto, split, tabletop }
enum ExpandedRightPaneTab: Equatable { case lyrics, queue }

func nextMusicPlayerLayoutPreference(_ current: MusicPlayerLayoutPreference) -> MusicPlayerLayoutPreference {
    switch current {
    case .auto: return .split
    case .split: return .tabletop
    case .tabletop: return .auto
    }
}

func resolveMusicPlayerLayoutPreferenceLabel(_ preference: MusicPlayerLayoutPreference) -> String {
    switch preference {
    case .auto: return "自动布局"
    case .split: return "左右布局"
    case .tabletop: return "上下陈列"
    }
}

func resolveLargeScreenGutterDp(widthDp: Int) -> Int { widthDp >= 840 ? 48 : 28 }
func resolveLargeScreenHorizontalPaddingDp(widthDp: Int) -> Int { widthDp >= 840 ? 48 : 24 }

private func hasRoomForTwoPanes(widthDp: Int, heightDp: Int, fontScale: Float) -> Bool {
    let minimumHeight = fontScale >= 1.3 ? 560 : 480
    return widthDp >= 636 && heightDp >= minimumHeight
}

private func hasUsableSplitPanes(widthDp: Int, hingeStartDp: Int?, hingeEndDp: Int?) -> Bool {
    guard let hingeStartDp, let hingeEndDp else { return widthDp >= 636 }
    return hingeStartDp - MUSIC_PLAYER_HINGE_CLEARANCE_DP >= 280 && widthDp - hingeEndDp - MUSIC_PLAYER_HINGE_CLEARANCE_DP >= 280
}

private func hasUsableTabletopPanes(heightDp: Int, hingeStartDp: Int?, hingeEndDp: Int?) -> Bool {
    guard let hingeStartDp, let hingeEndDp else { return heightDp >= 480 }
    return hingeStartDp - MUSIC_PLAYER_HINGE_CLEARANCE_DP >= 180 && heightDp - hingeEndDp - MUSIC_PLAYER_HINGE_CLEARANCE_DP >= 220
}

func resolveMusicPlayerLayout(widthDp: Int, isInPipMode: Bool, heightDp: Int = 800, fontScale: Float = 1, preference: MusicPlayerLayoutPreference = .auto, posture: AppFoldPosture = .none, hingeOrientation: AppHingeOrientation = .none, hingeStartDp: Int? = nil, hingeEndDp: Int? = nil, hasObstructingHinge: Bool = false) -> MusicPlayerLayout {
    if isInPipMode { return .pipArtwork }
    if hasObstructingHinge && hingeOrientation == .horizontal {
        return hasUsableTabletopPanes(heightDp: heightDp, hingeStartDp: hingeStartDp, hingeEndDp: hingeEndDp) ? .tabletop : .compactPager
    }
    if hasObstructingHinge && hingeOrientation == .vertical {
        return hasUsableSplitPanes(widthDp: widthDp, hingeStartDp: hingeStartDp, hingeEndDp: hingeEndDp) ? .expandedSplit : .compactPager
    }
    if widthDp >= 600 && widthDp > heightDp && heightDp < 480 { return .compactLandscape }
    if preference == .tabletop && heightDp >= 560 { return .tabletop }
    if preference == .split && hasRoomForTwoPanes(widthDp: widthDp, heightDp: heightDp, fontScale: fontScale) { return .expandedSplit }
    if posture == .tabletop && heightDp >= 480 { return .tabletop }
    if hasRoomForTwoPanes(widthDp: widthDp, heightDp: heightDp, fontScale: fontScale) { return .expandedSplit }
    return .compactPager
}

struct MusicExpandedSplitMetrics: Equatable {
    let primaryPaneWeight: Float
    let secondaryPaneWeight: Float
    let horizontalPaddingDp: Int
    let gutterDp: Int
    let maxContentWidthDp: Int
    let alignsToVerticalHinge: Bool
}

func resolveMusicExpandedSplitMetrics(availableWidthDp: Int, posture: AppFoldPosture, hingeOrientation: AppHingeOrientation, hingeStartDp: Int?, hingeEndDp: Int?, hasObstructingHinge: Bool) -> MusicExpandedSplitMetrics {
    let shouldAlign = (hasObstructingHinge || posture == .book) && hingeOrientation == .vertical && hingeStartDp != nil && hingeEndDp != nil && hasUsableSplitPanes(widthDp: availableWidthDp, hingeStartDp: hingeStartDp, hingeEndDp: hingeEndDp)
    if shouldAlign, let hingeStartDp, let hingeEndDp {
        let leftSpan = Float(max(hingeStartDp - MUSIC_PLAYER_HINGE_CLEARANCE_DP, 1))
        let rightSpan = Float(max(availableWidthDp - hingeEndDp - MUSIC_PLAYER_HINGE_CLEARANCE_DP, 1))
        let hingeGap = max(hingeEndDp - hingeStartDp + MUSIC_PLAYER_HINGE_CLEARANCE_DP * 2, MUSIC_PLAYER_HINGE_CLEARANCE_DP * 2)
        return MusicExpandedSplitMetrics(primaryPaneWeight: leftSpan, secondaryPaneWeight: rightSpan, horizontalPaddingDp: 0, gutterDp: hingeGap, maxContentWidthDp: max(availableWidthDp, 1), alignsToVerticalHinge: true)
    }
    return MusicExpandedSplitMetrics(primaryPaneWeight: 1, secondaryPaneWeight: 1.15, horizontalPaddingDp: resolveLargeScreenHorizontalPaddingDp(widthDp: availableWidthDp), gutterDp: resolveLargeScreenGutterDp(widthDp: availableWidthDp), maxContentWidthDp: LARGE_SCREEN_MAX_CONTENT_WIDTH_DP, alignsToVerticalHinge: false)
}

func shouldAnimateMusicPlayerLayoutTransition(from: MusicPlayerLayout, to: MusicPlayerLayout, reduceMotion: Bool) -> Bool {
    if reduceMotion || from == to { return false }
    return from != .pipArtwork && to != .pipArtwork
}

struct MusicTabletopPaneSizes: Equatable {
    let upperHeightDp: Int
    let hingeGapDp: Int
    let lowerHeightDp: Int
}

func resolveMusicTabletopPaneSizes(availableHeightDp: Int, hingeStartDp: Int? = nil, hingeEndDp: Int? = nil) -> MusicTabletopPaneSizes {
    let validHinge: Bool
    if let hingeStartDp, let hingeEndDp {
        validHinge = hingeStartDp >= 1 && hingeStartDp < availableHeightDp && hingeEndDp >= hingeStartDp + 1 && hingeEndDp <= availableHeightDp
    } else { validHinge = false }
    if !validHinge {
        let upper = Int(Float(availableHeightDp) * 0.48)
        return MusicTabletopPaneSizes(upperHeightDp: upper, hingeGapDp: 0, lowerHeightDp: max(availableHeightDp - upper, 0))
    }
    let upper = max(hingeStartDp! - MUSIC_PLAYER_HINGE_CLEARANCE_DP, 0)
    let gap = max(hingeEndDp! - hingeStartDp! + MUSIC_PLAYER_HINGE_CLEARANCE_DP * 2, 0)
    return MusicTabletopPaneSizes(upperHeightDp: upper, hingeGapDp: gap, lowerHeightDp: max(availableHeightDp - upper - gap, 0))
}

func resolveMusicArtworkSizeDp(availableWidthDp: Int, availableHeightDp: Int, layout: MusicPlayerLayout) -> Int {
    if availableWidthDp <= 0 || availableHeightDp <= 0 { return 0 }
    switch layout {
    case .compactPager:
        return min(max(availableWidthDp - 48, 0), max(availableHeightDp - 80, 0), 288)
    case .compactLandscape:
        return min(Int(Float(availableWidthDp) * 0.38), max(availableHeightDp - 48, 0), 280)
    case .expandedSplit:
        return min(max(availableWidthDp / 2 - 40, 0), max(availableHeightDp - 220, 100), 360)
    case .tabletop:
        return min(max(availableWidthDp / 2 - 48, 0), max(availableHeightDp / 2 - 48, 100), 285)
    case .pipArtwork:
        return min(availableWidthDp, availableHeightDp)
    }
}