import Foundation

/// 上游 LiveSiteRegistry.kt 的 Swift 对照：第三方直播站点注册表（按注册顺序枚举、按 id 查找）。
final class LiveSiteRegistry {
    static let shared = LiveSiteRegistry()
    private let lock = NSLock()
    private var order: [String] = []
    private var sites: [String: LiveSite] = [:]

    func register(_ site: LiveSite) {
        lock.lock(); defer { lock.unlock() }
        if sites[site.id] == nil { order.append(site.id) }
        sites[site.id] = site
    }

    func all() -> [LiveSite] {
        lock.lock(); defer { lock.unlock() }
        return order.compactMap { sites[$0] }
    }

    func get(_ id: String) -> LiveSite? {
        lock.lock(); defer { lock.unlock() }
        return sites[id]
    }

    func ids() -> [String] {
        lock.lock(); defer { lock.unlock() }
        return order
    }
}