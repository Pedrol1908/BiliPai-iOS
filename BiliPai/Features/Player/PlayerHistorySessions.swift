import Foundation

/// 上游 PlayerHistorySessions.kt 的 Swift 对照：跟随播放器对象（详情/小窗/后台所有权切换）共享同一 PlaybackHistorySession。
final class PlayerHistorySessions {
    static let shared = PlayerHistorySessions()
    private let table = NSMapTable<AnyObject, PlaybackHistorySession>.weakToStrongObjects()
    private let lock = NSLock()

    private init() {}

    func forPlayer(_ player: AnyObject) -> PlaybackHistorySession {
        lock.lock(); defer { lock.unlock() }
        if let existing = table.object(forKey: player) { return existing }
        let session = PlaybackHistorySession()
        table.setObject(session, forKey: player)
        return session
    }
}