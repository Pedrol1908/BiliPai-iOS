import Foundation

/// 上游 LinkOpenGate.kt 的 Swift 对照：防止短时间重复触发外链打开。
final class LinkOpenGate {
    private let windowMillis: Int64
    private let lock = NSLock()
    private var lastAcceptedAt: Int64?
    private var pending = false

    init(windowMillis: Int64 = 800) {
        self.windowMillis = max(windowMillis, 0)
    }

    func tryAcquire(now: Int64) -> Bool {
        lock.lock(); defer { lock.unlock() }
        if pending { return false }
        if let lastAcceptedAt, now - lastAcceptedAt < windowMillis { return false }
        lastAcceptedAt = now
        pending = true
        return true
    }

    func release() {
        lock.lock(); defer { lock.unlock() }
        pending = false
    }
}
