import Foundation

/// 上游 TopControlBarLayoutPolicy.kt 的 Swift 对照：播放器顶栏按方向/全屏/文件源显示操作与抽屉标签解析。
enum FullscreenTopBarItem: String, CaseIterable { case audio, cast, danmakuActions, engagement, dislike }
struct TopControlBarLayoutPolicy: Equatable {
    let showTitle: Bool
    let showStatus: Bool
    let showAudio: Bool
    let showCast: Bool
    let showDanmakuActions: Bool
    let showEngagement: Bool
    let showDislike: Bool
    var buttonWidthDp: Int { 42 }
    var buttonHeightDp: Int { 34 }
    var verticalPaddingDp: Int { 12 }
    var titleFontSp: Int { 16 }
    var statusFontSp: Int { 13 }
    var onlineCountFontSp: Int { 11 }
}

enum TopControlBarLayoutPolicyResolver {
    static let landscapeEndDrawerTabUpVideos = 3

    static func resolveTopControlBarLayoutPolicy(isPortrait: Bool, isFullscreen: Bool, horizontalScreen: Bool = true, isFileSource: Bool = false, isUgc: Bool = true, showFullscreenActionItems: Bool = true) -> TopControlBarLayoutPolicy {
        TopControlBarLayoutPolicy(showTitle: isFullscreen || (!horizontalScreen && !isPortrait), showStatus: !isPortrait && (isFullscreen || !horizontalScreen), showAudio: !isFileSource && isUgc && (!isFullscreen || !isPortrait), showCast: !isFileSource && (!isFullscreen || !isPortrait), showDanmakuActions: !isPortrait || isFullscreen, showEngagement: !isFileSource && isFullscreen && showFullscreenActionItems, showDislike: isUgc)
    }

    static func shouldApplyStatusBarPaddingToTopControlBar(isFullscreen: Bool = false, statusBarVisible: Bool? = nil) -> Bool {
        statusBarVisible ?? isFullscreen
    }

    static func shouldPollTopControlBarClock(showCurrentTime: Bool, hostLifecycleStarted: Bool) -> Bool { showCurrentTime && hostLifecycleStarted }
    static func shouldPollTopControlBarBattery(showBatteryLevel: Bool, hostLifecycleStarted: Bool) -> Bool { showBatteryLevel && hostLifecycleStarted }

    static func shouldShowFullscreenTopBarItem(isFullscreen: Bool, simplifiedPortrait: Bool, item: FullscreenTopBarItem, visibleTopBarItems: Set<FullscreenTopBarItem>) -> Bool {
        !isFullscreen || simplifiedPortrait || visibleTopBarItems.contains(item)
    }

    static func shouldShowLandscapeTopBarAuthor(isFullscreen: Bool, isPortrait: Bool, simplifiedPortrait: Bool, authorName: String) -> Bool {
        isFullscreen && !isPortrait && !simplifiedPortrait && !authorName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    static func resolveLandscapeEndDrawerSelectedTab(initialSelectedTab: Int, hasSeason: Bool, showAiSummaryTab: Bool, showUpVideosTab: Bool) -> Int {
        if initialSelectedTab == landscapeEndDrawerTabUpVideos && showUpVideosTab { return landscapeEndDrawerTabUpVideos }
        if initialSelectedTab == 2 && showAiSummaryTab { return 2 }
        if initialSelectedTab == 1 && hasSeason { return 1 }
        return 0
    }
}