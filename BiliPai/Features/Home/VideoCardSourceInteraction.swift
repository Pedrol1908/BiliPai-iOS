import Foundation

/// 上游 VideoCardSourceInteraction.kt 的 Swift 对照：卡片按压/待处理点击的瞬时输入状态与点击时间戳。
final class VideoCardSourceInteraction {
    private var pressed = false
    private(set) var clickPending = false
    private var pendingClickNs: Int64? = nil

    var preparing: Bool { pressed || clickPending }

    private func nowNs() -> Int64 { Int64(ProcessInfo.processInfo.systemUptime * 1_000_000_000) }

    func press() { pressed = true }
    func release() { pressed = false }

    func clickTimeNs() -> Int64 { pendingClickNs ?? nowNs() }

    func requestClick() {
        if !clickPending { pendingClickNs = nowNs() }
        clickPending = true
    }

    func cancel() {
        pressed = false
        pendingClickNs = nil
        clickPending = false
    }
}