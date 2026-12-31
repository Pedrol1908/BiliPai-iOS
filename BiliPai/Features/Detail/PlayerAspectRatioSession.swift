import Foundation
import Combine

/// 上游 PlayerAspectRatioSession.kt 的 Swift 对照：播放器内容级临时宽高比会话。
final class PlayerAspectRatioSession: ObservableObject {
    @Published private(set) var selection: VideoAspectRatio?
    func select(_ ratio: VideoAspectRatio) { selection = ratio }
}

final class PlayerAspectRatioSessions {
    static let shared = PlayerAspectRatioSessions()
    private var owners: [ObjectIdentifier: [String: PlayerAspectRatioSession]] = [:]
    private let lock = NSLock()
    private init() {}

    func forContent(owner: AnyObject, contentKey: String) -> PlayerAspectRatioSession {
        lock.lock(); defer { lock.unlock() }
        let ownerKey = ObjectIdentifier(owner)
        var entries = owners[ownerKey] ?? [:]
        let session: PlayerAspectRatioSession
        if let existing = entries[contentKey] { session = existing }
        else { session = PlayerAspectRatioSession(); entries[contentKey] = session }
        while entries.count > 16, let first = entries.keys.first { entries.removeValue(forKey: first) }
        owners[ownerKey] = entries
        return session
    }
}