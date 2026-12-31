import Foundation

/// 上游 VideoDanmakuRenderWorkState.kt 的 Swift 对照：弹幕画面工作是否继续（分屏/PiP 可见继续，进后台停止）。
enum RenderLifecycleState: Equatable {
    case foreground, background, inactive
}

enum VideoDanmakuRenderWorkPolicy {
    static func shouldRunDanmakuRenderWork(pageActive: Bool, lifecycleState: RenderLifecycleState, isInPipMode: Bool, inMultiWindowPlayback: Bool) -> Bool {
        if !pageActive || lifecycleState == .background { return false }
        if isInPipMode || inMultiWindowPlayback { return true }
        return lifecycleState == .foreground
    }
}