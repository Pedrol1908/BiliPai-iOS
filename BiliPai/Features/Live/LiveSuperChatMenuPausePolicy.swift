import Foundation

/// 上游 LiveSuperChatMenuPausePolicy.kt 的 Swift 对照：同一留言多个菜单关闭后才恢复计时。
final class LiveSuperChatMenuPausePolicy {
    private struct Hold {
        let startedAtMillis: Int64
        let startedAtEpochSeconds: Int64
        let count: Int
    }
    private var holds: [Int64: Hold] = [:]

    func open(id: Int64, nowMillis: Int64, nowEpochSeconds: Int64) {
        guard id > 0 else { return }
        if let hold = holds[id] {
            holds[id] = Hold(startedAtMillis: hold.startedAtMillis, startedAtEpochSeconds: hold.startedAtEpochSeconds, count: hold.count + 1)
        } else {
            holds[id] = Hold(startedAtMillis: nowMillis, startedAtEpochSeconds: nowEpochSeconds, count: 1)
        }
    }

    func close(id: Int64, nowMillis: Int64) -> Int64? {
        guard let hold = holds[id] else { return nil }
        if hold.count > 1 {
            holds[id] = Hold(startedAtMillis: hold.startedAtMillis, startedAtEpochSeconds: hold.startedAtEpochSeconds, count: hold.count - 1)
            return nil
        }
        holds.removeValue(forKey: id)
        return (max(nowMillis - hold.startedAtMillis, 0) + 999) / 1000
    }

    func isPaused(id: Int64) -> Bool { holds[id] != nil }

    func countdownTime(id: Int64, nowEpochSeconds: Int64) -> Int64 {
        holds[id]?.startedAtEpochSeconds ?? nowEpochSeconds
    }

    func clear() { holds.removeAll() }
}
