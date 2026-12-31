import Foundation

/// 上游 PortraitPrefetchWindowExecutor.kt 的 Swift 对照：管理竖屏滑动预取窗口在途任务（离开窗口取消、已在途不重复启动）。
final class PortraitPrefetchWindowExecutor<T> {
    private let keyOf: (T) -> String
    private let lock = NSLock()
    private var activeJobs: [String: Task<Void, Never>] = [:]

    init(keyOf: @escaping (T) -> String) { self.keyOf = keyOf }

    var activeKeys: Set<String> {
        lock.lock(); defer { lock.unlock() }
        return Set(activeJobs.keys)
    }

    func updateTargets(targets: [T], launchTarget: (T) -> Task<Void, Never>) {
        lock.lock(); defer { lock.unlock() }
        let desiredKeys = Set(targets.map(keyOf))
        for key in Array(activeJobs.keys) where !desiredKeys.contains(key) {
            activeJobs.removeValue(forKey: key)?.cancel()
        }
        for target in targets {
            let key = keyOf(target)
            if let existing = activeJobs[key], !existing.isCancelled { continue }
            activeJobs[key] = launchTarget(target)
        }
    }

    func cancelAll() {
        lock.lock(); defer { lock.unlock() }
        for task in activeJobs.values { task.cancel() }
        activeJobs.removeAll()
    }
}