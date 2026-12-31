import Foundation

/// 上游 AppUpdateAutoCheckGate.kt 的 Swift 对照：同一进程内自动更新检查只允许执行一次。
final class AppUpdateAutoCheckGate {
    static let shared = AppUpdateAutoCheckGate()
    private let lock = NSLock()
    private var checkedInProcess = false

    private init() {}

    func tryMarkChecked() -> Bool {
        lock.lock(); defer { lock.unlock() }
        if checkedInProcess { return false }
        checkedInProcess = true
        return true
    }

    func resetForTesting() {
        lock.lock(); defer { lock.unlock() }
        checkedInProcess = false
    }
}
