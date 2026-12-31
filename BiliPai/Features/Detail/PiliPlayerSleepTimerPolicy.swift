import Foundation

/// 上游 video/ui/overlay/PiliPlayerSleepTimer.kt 的 Swift 对照：定时睡眠状态机与“播完当前视频”结束条件。
enum PlaybackEndState: Equatable {
    case idle, buffering, ready, ended
}

/// 只有自然结束或播放错误才结束等待；用户暂停不触发退出。
func shouldFinishWaitingForCurrentVideoEnd(playbackState: PlaybackEndState, hasError: Bool) -> Bool {
    hasError || playbackState == .ended
}

enum PiliPlayerSleepTimerEffect: Equatable {
    case none
    case startCountdown(minutes: Int)
    case waitForCurrentEnd
    case pauseAndFinishTask
    case pauseAndShowWindDown(wasAfterCurrent: Bool)
}

/// 定时器生命周期跟随播放会话，而不是短暂的设置/浮层组合。
struct PiliPlayerSleepTimerState: Equatable {
    var selectedMinutes: Int? = nil
    var waitingForCurrentEnd: Bool = false
    var exitApp: Bool = false
    private var waiting = false

    mutating func setTimer(minutes: Int?) -> PiliPlayerSleepTimerEffect {
        cancel()
        guard let duration = minutes, duration > 0 else { return .none }
        selectedMinutes = duration
        return .startCountdown(minutes: duration)
    }

    /// 立即进入“播完当前视频”模式；不等待倒计时。
    mutating func waitForCurrentVideoEnd(playbackState: PlaybackEndState, hasError: Bool) -> PiliPlayerSleepTimerEffect {
        cancel()
        if shouldFinishWaitingForCurrentVideoEnd(playbackState: playbackState, hasError: hasError) {
            return finish(wasAfterCurrent: true)
        }
        waiting = true
        waitingForCurrentEnd = true
        return .waitForCurrentEnd
    }

    mutating func handlePlayerEvents(playbackState: PlaybackEndState, hasError: Bool) -> PiliPlayerSleepTimerEffect {
        if waiting && shouldFinishWaitingForCurrentVideoEnd(playbackState: playbackState, hasError: hasError) {
            return finish(wasAfterCurrent: true)
        }
        return .none
    }

    /// 单集循环不发送 ENDED；自动换集或循环回起点同样视为本集结束。
    mutating func handleAutoTransition() -> PiliPlayerSleepTimerEffect {
        if waiting { return finish(wasAfterCurrent: true) }
        return .none
    }

    mutating func cancel() {
        waiting = false
        selectedMinutes = nil
        waitingForCurrentEnd = false
    }

    /// 先清理等待监听，再暂停，避免播放状态回调重入 finish。
    mutating func finish(wasAfterCurrent: Bool) -> PiliPlayerSleepTimerEffect {
        cancel()
        return exitApp ? .pauseAndFinishTask : .pauseAndShowWindDown(wasAfterCurrent: wasAfterCurrent)
    }
}