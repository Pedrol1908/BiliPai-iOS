import Foundation

/// 上游 home/components/miuix/DragGestureInspector.kt 的 Swift 对照：主 pass 手势检查（首帧 down 立即回调起点与零位移，抬起回调结束，取消回调取消）。
enum DragGestureInspectionOutcome: String, Equatable {
    case started = "STARTED"
    case ended = "ENDED"
    case cancelled = "CANCELLED"
}

func shouldInspectDragGesturesOnMainPass() -> Bool { true }

func resolveDragGestureInspectionOutcome(hasUpEvent: Bool) -> DragGestureInspectionOutcome {
    hasUpEvent ? .ended : .cancelled
}

/// 起点后立刻派发一次零位移拖拽，保证下游状态初始化。
func shouldEmitZeroDragOnGestureStart() -> Bool { true }