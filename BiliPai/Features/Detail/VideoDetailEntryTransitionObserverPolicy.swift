import Foundation

/// 上游 video/screen/VideoDetailEntryTransitionObserver.kt 的 Swift 对照：详情入场转场完成判定（入口生命周期内锁存完成；defer 不延迟则立即完成；兜底超时按 fallbackDurationMillis 推导）。
struct VideoDetailEntryTransitionState: Equatable {
    var finished: Bool
    var fallbackTimeoutMillis: Int64
}

func resolveVideoDetailEntryTransitionInitialFinished(deferLoad: Bool) -> Bool { !deferLoad }

func resolveVideoDetailEntryFallbackTimeout(fallbackDurationMillis: Int64) -> Int64 {
    max(fallbackDurationMillis, 0)
}

func shouldFinishVideoDetailEntryTransition(alreadyFinished: Bool, sharedTransitionFinished: Bool, heroDriverFinished: Bool, navigationTransitionFinished: Bool) -> Bool {
    if alreadyFinished { return true }
    return sharedTransitionFinished || heroDriverFinished || navigationTransitionFinished
}

func shouldResetVideoDetailEntryFinishedOnDeferChange() -> Bool { false }