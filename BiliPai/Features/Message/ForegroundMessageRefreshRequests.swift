import Foundation

/// 上游 ForegroundMessageRefreshRequests.kt 的 Swift 对照：仅向前台同步会话转交刷新。
final class ForegroundMessageRefreshRequests {
    private final class Target {
        weak var owner: AnyObject?
        let identity: String
        let refresh: () -> Void
        var fetchInFlight = true
        init(owner: AnyObject, identity: String, refresh: @escaping () -> Void) { self.owner = owner; self.identity = identity; self.refresh = refresh }
    }
    private var target: Target?

    func bind(owner: AnyObject, identity: String, refresh: @escaping () -> Void) { target = Target(owner: owner, identity: identity, refresh: refresh) }
    func unbind(owner: AnyObject) { if target?.owner === owner { target = nil } }
    func setFetchInFlight(owner: AnyObject, fetching: Bool) { if target?.owner === owner { target?.fetchInFlight = fetching } }

    func request(identity: String, afterCurrentFetch: Bool) -> Bool {
        guard let current = target, current.identity == identity else { return false }
        if !current.fetchInFlight || afterCurrentFetch { current.refresh() }
        return true
    }
}