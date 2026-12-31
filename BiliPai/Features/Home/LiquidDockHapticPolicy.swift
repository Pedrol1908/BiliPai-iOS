import Foundation

/// 上游 LiquidDockHapticPolicy.kt 的 Swift 对照：底栏 Dock 拖动槽位切换触感反馈（含 8% 滞回与 50ms 冷却）。
final class LiquidDockHapticPolicy {
    private var count = 0
    private var slot = 0
    private var origin: Float = 0
    private var slop: Float = 0
    private var active = false
    private var lastFeedbackMs: Int64?
    private var emitted = false

    func start(position: Float, itemCount: Int, touchSlopSlots: Float) {
        count = max(itemCount, 0)
        origin = position.isFinite ? min(max(position, 0), Float(max(count - 1, 0))) : 0
        slot = Int(origin.rounded())
        slop = max(touchSlopSlots, 0)
        active = false
        emitted = false
        lastFeedbackMs = nil
    }

    func update(position: Float, nowMs: Int64) -> Bool {
        if count <= 1 || !position.isFinite { return false }
        let value = min(max(position, 0), Float(count - 1))
        let starting = !active && abs(value - origin) > slop
        if !active && !starting { return false }
        active = true
        let next: Int
        if value > Float(slot) + 0.58 || value < Float(slot) - 0.58 {
            next = min(max(Int(value.rounded()), 0), count - 1)
        } else { next = slot }
        let crossed = next != slot
        slot = next
        if !starting && !crossed { return false }
        if let last = lastFeedbackMs, nowMs - last < 50 { return false }
        lastFeedbackMs = nowMs
        emitted = true
        return true
    }

    func finish() -> Bool {
        let hadFeedback = emitted
        count = 0; active = false; emitted = false; lastFeedbackMs = nil
        return hadFeedback
    }
}