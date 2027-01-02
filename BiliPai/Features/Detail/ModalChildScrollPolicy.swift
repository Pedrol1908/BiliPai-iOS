import Foundation

/// 上游 video/ui/components/ModalChildScroll.kt 的 Swift 对照：弹窗子列表先消费手势，仅截断到达边界后的剩余位移，避免详情页跟随滚动。
struct ModalChildScrollDelta: Equatable {
    var x: Float
    var y: Float
}

func resolveModalRemainingScrollConsumption(availableY: Float) -> Float { availableY }

/// 仅用户手势且剩余 y 非 0 时拦截剩余位移；x 始终 0。
func resolveModalChildPostScrollConsumed(availableX: Float, availableY: Float, isUserInput: Bool) -> ModalChildScrollDelta {
    if !isUserInput || availableY == 0 { return ModalChildScrollDelta(x: 0, y: 0) }
    return ModalChildScrollDelta(x: 0, y: resolveModalRemainingScrollConsumption(availableY: availableY))
}

func resolveModalChildPostFlingVelocity(availableX: Float, availableY: Float) -> ModalChildScrollDelta {
    ModalChildScrollDelta(x: 0, y: availableY)
}

func shouldModalChildInterceptFling() -> Bool { true }