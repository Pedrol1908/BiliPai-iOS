import Foundation

/// 上游 video/ui/components/PlayerPopupHostState.kt 的 Swift 对照：宿主退场/脱离窗口/非活跃时停止创建原生弹窗。
struct PlayerPopupHostState: Equatable {
    var isExiting: Bool = false
    var visualWorkAllowed: Bool = true
    var isDestroyed: Bool = false
    var isAttachedToWindow: Bool = true
    var isResumed: Bool = true
}

func resolvePlayerPopupHostActive(_ state: PlayerPopupHostState) -> Bool {
    if state.isExiting || !state.visualWorkAllowed || state.isDestroyed { return false }
    return state.isAttachedToWindow && state.isResumed
}

func shouldDismissPlayerPopupHost(isExiting: Bool) -> Bool {
    isExiting
}