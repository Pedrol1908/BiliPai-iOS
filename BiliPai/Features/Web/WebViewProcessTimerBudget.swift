import Foundation

/// 上游 WebViewProcessTimerBudget.kt 的 Swift 对照：按活跃持有者数量管理 Web 进程计时器预算状态。
final class WebViewProcessTimerBudget {
    static let shared = WebViewProcessTimerBudget()
    private var owners = Set<ObjectIdentifier>()
    private(set) var paused = false
    private init() {}

    func activate(owner: AnyObject) {
        owners.insert(ObjectIdentifier(owner))
        paused = false
    }

    func deactivate(owner: AnyObject) {
        let key = ObjectIdentifier(owner)
        let existed = owners.remove(key) != nil
        if existed && owners.isEmpty { paused = true }
    }

    func discard(owner: AnyObject) {
        owners.remove(ObjectIdentifier(owner))
        if owners.isEmpty { paused = true }
    }
}