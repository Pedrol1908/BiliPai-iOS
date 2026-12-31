import Foundation

/// 上游 VideoProgressDisplayPolicy.kt 的 Swift 对照：移动端列表入口转发共享进度显示策略。
func resolveVideoDisplayProgressState(serverProgressSec: Int, durationSec: Int, localPositionMs: Int64 = 0, viewAt: Int64 = 0) -> VideoProgressDisplayState {
    CoreVideoProgressDisplayPolicy.resolveVideoDisplayProgressState(serverProgressSec: serverProgressSec, durationSec: durationSec, localPositionMs: localPositionMs, viewAt: viewAt)
}