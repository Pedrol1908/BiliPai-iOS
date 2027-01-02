import Foundation

/// 上游 video/ui/components/PlayerPanelPopupBackHandler.kt 的 Swift 对照：播放器与其他独立弹窗共用当前窗口的返回手势回调注册与清理。
enum PlayerPanelBackEvent: Equatable {
    case started, progress(Float), cancelled, completed
}

struct PlayerPanelBackCallbacks {
    var onStarted: () -> Void
    var onProgress: (Float) -> Void
    var onCancelled: () -> Void
    var onCompleted: () -> Void
}

func dispatchPlayerPanelBackEvent(_ event: PlayerPanelBackEvent, callbacks: PlayerPanelBackCallbacks) {
    switch event {
    case .started: callbacks.onStarted()
    case .progress(let progress): callbacks.onProgress(min(max(progress, 0), 1))
    case .cancelled: callbacks.onCancelled()
    case .completed: callbacks.onCompleted()
    }
}

func shouldUsePredictivePlayerPanelBack(isPredictiveSupported: Bool, prefersPredictive: Bool) -> Bool {
    isPredictiveSupported && prefersPredictive
}