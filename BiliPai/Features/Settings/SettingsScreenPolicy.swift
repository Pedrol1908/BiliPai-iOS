import Foundation

/// 上游 SettingsScreenPolicy.kt 的 Swift 对照：设置页底栏滚动显隐、返回目标优先级与底栏预留高度。
enum SettingsBackTarget: Equatable {
    case none, cacheAnimation, cacheDialog, pathDialog, imageSavePathDialog, easterEggDialog, donateDialog, releaseDisclaimerDialog, updateResult, changelogResult
}

struct SettingsBottomBarScrollState: Equatable {
    let firstVisibleItemIndex: Int
    let firstVisibleItemScrollOffset: Int
}

struct SettingsBottomBarScrollTracker: Equatable {
    var previousState: SettingsBottomBarScrollState
    var accumulatedDeltaPx: Int = 0
}

struct SettingsBottomBarScrollUpdate: Equatable {
    let tracker: SettingsBottomBarScrollTracker
    let bottomBarVisible: Bool?
}

enum SettingsScreenPolicy {
    static func reduceSettingsBottomBarScroll(tracker: SettingsBottomBarScrollTracker, currentState: SettingsBottomBarScrollState, topRevealThresholdPx: Int, directionThresholdPx: Int) -> SettingsBottomBarScrollUpdate {
        let previous = tracker.previousState
        if currentState.firstVisibleItemIndex == 0 && currentState.firstVisibleItemScrollOffset <= topRevealThresholdPx {
            return SettingsBottomBarScrollUpdate(tracker: SettingsBottomBarScrollTracker(previousState: currentState), bottomBarVisible: true)
        }
        if currentState.firstVisibleItemIndex != previous.firstVisibleItemIndex {
            let itemDirection = currentState.firstVisibleItemIndex < previous.firstVisibleItemIndex ? -1 : 1
            return SettingsBottomBarScrollUpdate(tracker: SettingsBottomBarScrollTracker(previousState: currentState), bottomBarVisible: itemDirection < 0)
        }
        let frameDeltaPx = currentState.firstVisibleItemScrollOffset - previous.firstVisibleItemScrollOffset
        let continuesDirection = tracker.accumulatedDeltaPx == 0 || frameDeltaPx == 0 || ((tracker.accumulatedDeltaPx > 0) == (frameDeltaPx > 0))
        let accumulated = continuesDirection ? tracker.accumulatedDeltaPx + frameDeltaPx : frameDeltaPx
        let visibility: Bool?
        if accumulated >= directionThresholdPx { visibility = false }
        else if accumulated <= -directionThresholdPx { visibility = true }
        else { visibility = nil }
        return SettingsBottomBarScrollUpdate(tracker: SettingsBottomBarScrollTracker(previousState: currentState, accumulatedDeltaPx: visibility == nil ? accumulated : 0), bottomBarVisible: visibility)
    }

    static func resolveSettingsBackTarget(showCacheAnimation: Bool = false, showCacheDialog: Bool = false, showPathDialog: Bool = false, showImageSavePathDialog: Bool = false, showEasterEggDialog: Bool = false, showDonateDialog: Bool = false, showReleaseDisclaimerDialog: Bool = false, showUpdateResult: Bool = false, showChangelogResult: Bool = false) -> SettingsBackTarget {
        if showChangelogResult { return .changelogResult }
        if showUpdateResult { return .updateResult }
        if showReleaseDisclaimerDialog { return .releaseDisclaimerDialog }
        if showDonateDialog { return .donateDialog }
        if showEasterEggDialog { return .easterEggDialog }
        if showImageSavePathDialog { return .imageSavePathDialog }
        if showPathDialog { return .pathDialog }
        if showCacheDialog && !showCacheAnimation { return .cacheDialog }
        if showCacheAnimation { return .cacheAnimation }
        return .none
    }

    static func resolveSettingsBottomBarReservedPadding(bottomBarVisible: Bool, isBottomBarFloating: Bool, bottomBarLabelMode: Int, isTablet: Bool) -> Int {
        if !bottomBarVisible { return 0 }
        let floatingBodyHeight: Int
        switch bottomBarLabelMode {
        case 0: floatingBodyHeight = isTablet ? 76 : 70
        case 2: floatingBodyHeight = isTablet ? 56 : 54
        default: floatingBodyHeight = isTablet ? 68 : 62
        }
        let dockedBodyHeight: Int
        switch bottomBarLabelMode {
        case 0: dockedBodyHeight = 72
        case 2: dockedBodyHeight = isTablet ? 52 : 56
        default: dockedBodyHeight = 64
        }
        let floatingInset = isBottomBarFloating ? (isTablet ? 20 : 16) : 0
        return isBottomBarFloating ? floatingBodyHeight + floatingInset : dockedBodyHeight
    }

    static func resolveSettingsContentBottomPadding(navigationBarsBottom: Int, bottomBarVisible: Bool, isBottomBarFloating: Bool, bottomBarLabelMode: Int, isTablet: Bool) -> Int {
        max(navigationBarsBottom, 0) + resolveSettingsBottomBarReservedPadding(bottomBarVisible: bottomBarVisible, isBottomBarFloating: isBottomBarFloating, bottomBarLabelMode: bottomBarLabelMode, isTablet: isTablet)
    }
}