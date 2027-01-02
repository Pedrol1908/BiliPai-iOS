import Foundation

/// 上游 video/ui/overlay/NextWatchOverlay.kt 的 Swift 对照：下一集/推荐续播浮层（建议项、播放结束显示、倒计时自动播、关闭与生命周期前台判定）。
struct NextWatchOverlaySpec: Equatable {
    var visible: Bool
    var suggestionBvid: String?
    var suggestionTitle: String?
    var countdownSeconds: Int
    var canAutoPlay: Bool
    var lifecycleResumed: Bool
    var usesFade: Bool = true
}

func resolveNextWatchOverlaySpec(hasSuggestion: Bool, suggestionBvid: String?, suggestionTitle: String?, playbackEnded: Bool, countdownSeconds: Int, lifecycleResumed: Bool, dismissed: Bool) -> NextWatchOverlaySpec {
    let visible = hasSuggestion && playbackEnded && !dismissed
    return NextWatchOverlaySpec(visible: visible, suggestionBvid: visible ? suggestionBvid : nil, suggestionTitle: visible ? suggestionTitle : nil, countdownSeconds: max(countdownSeconds, 0), canAutoPlay: visible && lifecycleResumed && countdownSeconds <= 0, lifecycleResumed: lifecycleResumed)
}

func shouldAutoAdvanceNextWatch(countdownSeconds: Int, lifecycleResumed: Bool) -> Bool { countdownSeconds <= 0 && lifecycleResumed }
func resolveNextWatchDismissedTemporarily() -> Bool { true }