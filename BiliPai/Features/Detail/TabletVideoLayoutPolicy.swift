import Foundation

/// 上游 TabletVideoLayoutPolicy.kt 的 Swift 对照：平板/折叠屏播放器布局比例、影院模式、次级面板模式与标签测量。
enum TabletSecondaryTab: Equatable { case related, comments, queue }
enum TabletLayoutCommentPanelWidthPreset: Equatable { case compact, standard, wide, ultraWide }
enum AppFoldPosture: Equatable { case none, tabletop, book }

struct TabletVideoLayoutPolicy: Equatable {
    let primaryRatio: Float
    let playerMaxWidthDp: Int
    let infoMaxWidthDp: Int
    var useTabletopLayout: Bool = false
}

enum TabletSecondaryPaneMode: Equatable { case expanded, compact, collapsed }

struct TabletSecondaryTabLabelSet: Equatable {
    let displayLabels: [String]
    let measurementLabels: [String]
}

let PHONE_THEATER_BODY_DIM_ALPHA: Float = 0.42

enum TabletVideoLayoutPolicyResolver {
    static func resolveTabletTheaterModeActive(requested: Bool, companionPane: Bool, useTabletopLayout: Bool) -> Bool {
        requested && !companionPane && !useTabletopLayout
    }

    static func resolveTabletTheaterPlayerSizeDp(availableWidthDp: Float, screenHeightDp: Int, isTheaterMode: Bool, useTabletopLayout: Bool, policyMaxWidthDp: Int) -> (Float, Float) {
        let safeWidth = max(availableWidthDp, 1)
        if !isTheaterMode {
            if !useTabletopLayout && screenHeightDp >= 1 && screenHeightDp <= 479 {
                let maxCompactHeight = max(Float(screenHeightDp) * 0.68, 180)
                let width = min(safeWidth, Float(policyMaxWidthDp), maxCompactHeight * 16 / 9)
                return (width, width * 9 / 16)
            }
            let width = min(safeWidth, Float(policyMaxWidthDp))
            return (width, width * 9 / 16)
        }
        let maxStageHeight = max(Float(screenHeightDp) * 0.68, 240)
        let width = min(safeWidth, maxStageHeight * 16 / 9)
        return (width, width * 9 / 16)
    }

    static func resolvePhoneTheaterModeActive(requested: Bool, useTabletLayout: Bool, isFullscreenMode: Bool, isInPipMode: Bool, isPortraitFullscreen: Bool) -> Bool {
        requested && !useTabletLayout && !isFullscreenMode && !isInPipMode && !isPortraitFullscreen
    }

    static func resolvePhoneTheaterStageHeightDp(baseInlineHeightDp: Float, screenHeightDp: Int, isTheaterMode: Bool) -> Float {
        let safeBase = max(baseInlineHeightDp, 1)
        if !isTheaterMode { return safeBase }
        let targetCap = max(Float(screenHeightDp) * 0.44, safeBase)
        return min(targetCap, safeBase * 1.42)
    }

    static func shouldHideTabletSecondaryPane(paneMode: TabletSecondaryPaneMode, useThreePaneLayout: Bool, useTabletopLayout: Bool) -> Bool {
        paneMode == .collapsed && !useThreePaneLayout && !useTabletopLayout
    }

    static func nextTabletSecondaryPaneMode(_ current: TabletSecondaryPaneMode) -> TabletSecondaryPaneMode {
        switch current { case .expanded: return .compact; case .compact: return .collapsed; case .collapsed: return .expanded }
    }

    static func resolveTabletPrimaryRatio(basePrimaryRatio: Float, secondaryPaneMode: TabletSecondaryPaneMode) -> Float {
        switch secondaryPaneMode {
        case .expanded: return basePrimaryRatio
        case .compact: return min(basePrimaryRatio + 0.08, 0.80)
        case .collapsed: return min(basePrimaryRatio + 0.14, 0.86)
        }
    }

    static func resolveTabletPrimaryRatio(basePrimaryRatio: Float, secondaryCollapsed: Bool) -> Float {
        resolveTabletPrimaryRatio(basePrimaryRatio: basePrimaryRatio, secondaryPaneMode: secondaryCollapsed ? .collapsed : .expanded)
    }

    static func resolveTabletVideoLayoutPolicy(widthDp: Int, foldPosture: AppFoldPosture = .none, heightDp: Int = Int.max) -> TabletVideoLayoutPolicy {
        let useTabletop = foldPosture == .tabletop
        let compactLandscapePhone = !useTabletop && heightDp >= 1 && heightDp <= 479
        if widthDp >= 1600 {
            return TabletVideoLayoutPolicy(primaryRatio: 0.66, playerMaxWidthDp: 1240, infoMaxWidthDp: 1160, useTabletopLayout: useTabletop)
        }
        if compactLandscapePhone {
            return TabletVideoLayoutPolicy(primaryRatio: 0.56, playerMaxWidthDp: 1080, infoMaxWidthDp: 1000, useTabletopLayout: false)
        }
        return TabletVideoLayoutPolicy(primaryRatio: useTabletop ? 0.55 : 0.72, playerMaxWidthDp: 1080, infoMaxWidthDp: 1000, useTabletopLayout: useTabletop)
    }

    static func resolveTabletSecondaryDefaultTabIndex(tabs: [TabletSecondaryTab], preferRelated: Bool) -> Int {
        let preferred: TabletSecondaryTab = preferRelated ? .related : .comments
        return tabs.firstIndex(of: preferred) ?? 0
    }

    static func resolveTabletCommentTabIndex(tabs: [TabletSecondaryTab]) -> Int? {
        tabs.firstIndex(of: .comments)
    }

    static func shouldShowTabletSecondaryDanmakuActions(enabled: Bool = true) -> Bool { enabled }

    static func resolveTabletSecondaryTabLabels(tabs: [TabletSecondaryTab], externalQueueTitle: String, showCommentCount: Bool, formattedCommentCount: String?, commentCountPattern: String, resolveBaseLabel: (TabletSecondaryTab) -> String, formatCommentLabelWithCount: (String) -> String) -> TabletSecondaryTabLabelSet {
        var displayLabels: [String] = []
        var measurementLabels: [String] = []
        for tab in tabs {
            let baseLabel = tab == .queue ? externalQueueTitle : resolveBaseLabel(tab)
            if tab == .comments && showCommentCount {
                displayLabels.append(formattedCommentCount.map { formatCommentLabelWithCount($0) } ?? baseLabel)
                measurementLabels.append(commentCountPattern)
            } else {
                displayLabels.append(baseLabel)
                measurementLabels.append(baseLabel)
            }
        }
        return TabletSecondaryTabLabelSet(displayLabels: displayLabels, measurementLabels: measurementLabels)
    }
}

extension TabletLayoutCommentPanelWidthPreset {
    func scaleWidth(widthDp: Float) -> Float {
        switch self {
        case .compact: return widthDp * 0.85
        case .standard: return widthDp
        case .wide: return widthDp * 1.15
        case .ultraWide: return widthDp * 1.30
        }
    }
}