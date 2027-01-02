import Foundation

/// 上游 message/notification/MessageNotificationTransaction.kt 的 Swift 对照：跨进程通知检查锁文件、互斥重试间隔与取消门控。
let MESSAGE_NOTIFICATION_LOCK_FILE_NAME = "message_notification_check.lock"
let MESSAGE_NOTIFICATION_LOCK_RETRY_MS: Int64 = 100

struct MessageNotificationTransactionPolicy {
    let lockFileName: String
    let retryIntervalMs: Int64

    init(lockFileName: String = MESSAGE_NOTIFICATION_LOCK_FILE_NAME, retryIntervalMs: Int64 = MESSAGE_NOTIFICATION_LOCK_RETRY_MS) {
        self.lockFileName = lockFileName
        self.retryIntervalMs = retryIntervalMs
    }

    func lockFileURL(filesDirectory: URL) -> URL { filesDirectory.appendingPathComponent(lockFileName) }

    /// 获取锁失败时等待重试；任务取消立即抛出 CancellationError，不无限等待。
    func acquireLoop<Lock>(isCancelled: () -> Bool, tryLock: () -> Lock?) async throws -> Lock {
        while true {
            if isCancelled() { throw CancellationError() }
            if let lock = tryLock() { return lock }
            try await Task.sleep(nanoseconds: UInt64(max(retryIntervalMs, 1)) * 1_000_000)
        }
    }

    func executeWithLock<T>(lock: AnyObject, release: (AnyObject) -> Void, block: () async throws -> T) async rethrows -> T {
        defer { release(lock) }
        return try await block()
    }
}