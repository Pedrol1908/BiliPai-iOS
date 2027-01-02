import Foundation

/// 上游 nearby/NearbyReceiveStageOverlay.kt 的 Swift 对照：接力接收舞台（仅上滑推回触发拒绝：位移过阈值或上滑快速甩动需过最小距离与速度门槛、三态退出枚举）。
enum NearbyReceiveStageExitSpec: String, Equatable { case none = "NONE", accepting = "ACCEPTING", rejecting = "REJECTING" }

func shouldTriggerNearbyReceiveRejectSpec(dragYPx: Float, velocityYPxPerSec: Float, distanceThresholdPx: Float, velocityThresholdPxPerSec: Float, minFlingDistancePx: Float) -> Bool {
    if dragYPx <= -distanceThresholdPx { return true }
    return dragYPx <= -minFlingDistancePx && velocityYPxPerSec <= -velocityThresholdPxPerSec
}

func resolveNearbyReceiveStageExitSpec(dragging: Bool, rejectTriggered: Bool, accepted: Bool) -> NearbyReceiveStageExitSpec {
    if accepted { return .accepting }
    if rejectTriggered { return .rejecting }
    return .none
}