import Foundation

/// 上游 MessageUserInfoLoader.kt 的 Swift 对照：收件箱/分享会话选择器共享用户资料补全、账号隔离 LRU 缓存与并发请求合并。
final class MessageUserInfoLoader {
    private let maxCachedUsers = 256
    private let accountIdentity: () -> String
    private let fetchUserCardInfo: (Int64) async -> UserBasicInfo?
    private let fetchSpaceUserInfo: (Int64) async -> UserBasicInfo?
    private let lock = NSLock()
    private var accountIdentityValue: String
    private var users: [Int64: UserBasicInfo] = [:]
    private var accessOrder: [Int64] = []
    private var inFlight: [String: Task<UserBasicInfo?, Never>] = [:]

    init(accountIdentity: @escaping () -> String = { "" }, fetchUserCardInfo: @escaping (Int64) async -> UserBasicInfo?, fetchSpaceUserInfo: @escaping (Int64) async -> UserBasicInfo?) {
        self.accountIdentity = accountIdentity
        self.accountIdentityValue = accountIdentity()
        self.fetchUserCardInfo = fetchUserCardInfo
        self.fetchSpaceUserInfo = fetchSpaceUserInfo
    }

    func clear() {
        lock.lock(); defer { lock.unlock() }
        users.removeAll()
        accessOrder.removeAll()
        inFlight.removeAll()
    }

    private func touch(_ mid: Int64) {
        accessOrder.removeAll { $0 == mid }
        accessOrder.append(mid)
    }

    private func enforceLimit() {
        while users.count > maxCachedUsers, let eldest = accessOrder.first {
            accessOrder.removeFirst()
            users.removeValue(forKey: eldest)
        }
    }

    private func syncAccountLocked() {
        let current = accountIdentity()
        if accountIdentityValue != current {
            users.removeAll()
            accessOrder.removeAll()
            accountIdentityValue = current
        }
    }

    func cached(mid: Int64) -> UserBasicInfo? {
        lock.lock(); defer { lock.unlock() }
        syncAccountLocked()
        guard let info = users[mid] else { return nil }
        touch(mid)
        return info
    }

    func remember(_ info: UserBasicInfo, identity: String? = nil) -> UserBasicInfo? {
        lock.lock(); defer { lock.unlock() }
        let currentIdentity = identity ?? accountIdentity()
        if currentIdentity != accountIdentity() { return nil }
        syncAccountLocked()
        guard let merged = InboxUserInfoResolver.mergeFetchedUserInfo(existing: users[info.mid], fetched: info) else { return nil }
        users[info.mid] = merged
        touch(info.mid)
        enforceLimit()
        return merged
    }

    private func isProfileSatisfied(_ info: UserBasicInfo?, verifySpaceProfile: Bool) -> Bool {
        if !InboxUserInfoResolver.hasCompleteUserInfo(info) { return false }
        return !verifySpaceProfile || info?.hasSpaceProfile != nil
    }

    private func isMissingUserResponseCode(_ code: Int) -> Bool { code == -404 || code == -400 }

    func fetch(mid: Int64, verifySpaceProfile: Bool = false) async -> UserBasicInfo? {
        if mid <= 0 { return nil }
        let identity = accountIdentity()
        let existing = cached(mid: mid)
        if isProfileSatisfied(existing, verifySpaceProfile: verifySpaceProfile) { return existing }
        let key = identity + ":" + String(mid)
        lock.lock()
        let task: Task<UserBasicInfo?, Never>
        if let running = inFlight[key] {
            task = running
            lock.unlock()
        } else {
            task = Task { [weak self] in
                guard let self else { return nil }
                let latestExisting = self.cached(mid: mid)
                if self.isProfileSatisfied(latestExisting, verifySpaceProfile: verifySpaceProfile) { return latestExisting }
                let cardInfo = InboxUserInfoResolver.mergeFetchedUserInfo(existing: latestExisting, fetched: await self.fetchUserCardInfo(mid))
                let user: UserBasicInfo?
                if cardInfo?.hasSpaceProfile == false { user = cardInfo }
                else if self.isProfileSatisfied(cardInfo, verifySpaceProfile: verifySpaceProfile) { user = cardInfo }
                else { user = InboxUserInfoResolver.mergeFetchedUserInfo(existing: cardInfo, fetched: await self.fetchSpaceUserInfo(mid)) }
                let remembered = user.flatMap { self.remember($0, identity: identity) }
                self.lock.lock()
                self.inFlight.removeValue(forKey: key)
                self.lock.unlock()
                return remembered
            }
            inFlight[key] = task
            lock.unlock()
        }
        return await task.value
    }
}