import Foundation

/// 上游 HomeBottomBarScrollPolicy.kt 的 Swift 对照：首页底栏滚动显隐意图、采样门槛与 chrome 偏移。
enum HomeBottomBarScrollVisibilityIntent: Equatable {
    case show, hide
}

struct HomeBottomBarScrollState: Equatable {
    let firstVisibleItem: Int
    let scrollOffset: Int
}

struct HomeBottomBarScrollUpdate: Equatable {
    let state: HomeBottomBarScrollState
    let visibilityIntent: HomeBottomBarScrollVisibilityIntent?
}

enum HomeBottomBarScrollPolicy {
    static func reduceHomeBottomBarListScroll(previousState: HomeBottomBarScrollState, firstVisibleItem: Int, scrollOffset: Int, isVideoNavigating: Bool, contentInteractionRestored: Bool = false, topRevealThresholdPx: Int = 100, offsetHysteresisPx: Int = 200) -> HomeBottomBarScrollUpdate {
        let nextState = HomeBottomBarScrollState(firstVisibleItem: firstVisibleItem, scrollOffset: scrollOffset)
        if isVideoNavigating && !contentInteractionRestored {
            return HomeBottomBarScrollUpdate(state: nextState, visibilityIntent: nil)
        }
        let intent: HomeBottomBarScrollVisibilityIntent?
        if firstVisibleItem == 0 && scrollOffset < topRevealThresholdPx { intent = .show }
        else if firstVisibleItem > previousState.firstVisibleItem { intent = .hide }
        else if firstVisibleItem < previousState.firstVisibleItem { intent = .show }
        else if scrollOffset > previousState.scrollOffset + offsetHysteresisPx { intent = .hide }
        else if scrollOffset < previousState.scrollOffset - offsetHysteresisPx { intent = .show }
        else { intent = nil }
        return HomeBottomBarScrollUpdate(state: nextState, visibilityIntent: intent)
    }

    static func shouldEmitBottomBarScrollSample(previousEmittedItem: Int, previousEmittedOffset: Int, firstVisibleItem: Int, scrollOffset: Int, topRevealThresholdPx: Int = 100, sampleStepPx: Int = 40) -> Bool {
        if firstVisibleItem != previousEmittedItem { return true }
        if firstVisibleItem == 0 && scrollOffset < topRevealThresholdPx { return true }
        return abs(scrollOffset - previousEmittedOffset) >= sampleStepPx
    }

    static func resolveBottomBarChromeScrollOffset(firstVisibleItem: Int, scrollOffset: Int, offscreenOffset: Float = 1000) -> Float {
        firstVisibleItem == 0 ? Float(max(0, scrollOffset)) : offscreenOffset
    }
}