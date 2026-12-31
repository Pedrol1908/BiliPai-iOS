import Foundation

/// 上游 PlayerBackgroundPlaybackSession.kt 的 Swift 对照：按播放器/内容隔离的后台播放选择会话与注册表（生命周期监听由 AVPlayer 层绑定）。
final class PlayerBackgroundPlaybackSession {
    private var selectionValue: Bool? = nil
    var selection: Bool? { selectionValue }

    func select(_ enabled: Bool) { selectionValue = enabled }
    func clear() { selectionValue = nil }
    func effective(default defaultValue: Bool) -> Bool { selectionValue ?? defaultValue }

    func saveIfRemembered(remembered: Bool, enabled: Bool, save: (Bool) -> Void) {
        if remembered { save(enabled) }
    }
}

final class PlayerBackgroundPlaybackSessions {
    private let lock = NSLock()
    private var owners: [ObjectIdentifier: [String: PlayerBackgroundPlaybackSession]] = [:]

    func forContent(owner: AnyObject, key: String) -> PlayerBackgroundPlaybackSession {
        lock.lock(); defer { lock.unlock() }
        let ownerKey = ObjectIdentifier(owner)
        var entries = owners[ownerKey] ?? [:]
        if let existing = entries[key] { return existing }
        let session = PlayerBackgroundPlaybackSession()
        entries[key] = session
        while entries.count > 16, let firstKey = entries.keys.first { entries.removeValue(forKey: firstKey) }
        owners[ownerKey] = entries
        return session
    }

    func selection(owner: AnyObject?, key: String?) -> Bool? {
        guard let owner, let key else { return nil }
        lock.lock(); defer { lock.unlock() }
        return owners[ObjectIdentifier(owner)]?[key]?.selection
    }

    func clear(owner: AnyObject?) {
        guard let owner else { return }
        lock.lock(); defer { lock.unlock() }
        owners[ObjectIdentifier(owner)]?.values.forEach { $0.clear() }
    }

    func effective(owner: AnyObject?, key: String?, default defaultValue: Bool) -> Bool {
        guard let owner, let key else { return defaultValue }
        lock.lock(); defer { lock.unlock() }
        return owners[ObjectIdentifier(owner)]?[key]?.effective(default: defaultValue) ?? defaultValue
    }
}