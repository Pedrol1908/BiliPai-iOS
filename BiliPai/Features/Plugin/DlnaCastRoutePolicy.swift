import Foundation

/// 上游 DlnaCastRoutePolicy.kt 的 Swift 对照：DLNA SSDP 可见设备转插件路由、快照与选择解析。
struct DlnaSsdpDevice: Equatable { let location: String; let st: String; let server: String }
struct VisibleDlnaDevice: Equatable { let device: DlnaSsdpDevice; let title: String; let subtitle: String }
enum DlnaRouteSelection: Equatable { case ssdp(DlnaSsdpDevice) }
struct DlnaRouteSnapshot: Equatable { let routes: [CastPluginRoute]; let ssdpCache: [String: DlnaSsdpDevice] }

enum DlnaCastRoutePolicy {
    static func toDlnaCastRoute(device: VisibleDlnaDevice) -> CastPluginRoute {
        CastPluginRoute(routeId: "ssdp:\(device.device.location)", name: device.title, description: device.subtitle)
    }

    static func buildDlnaRouteSnapshot(visibleSsdpDevices: [VisibleDlnaDevice]) -> DlnaRouteSnapshot {
        let routes = visibleSsdpDevices.map { toDlnaCastRoute(device: $0) }
        var cache: [String: DlnaSsdpDevice] = [:]
        for device in visibleSsdpDevices { cache[toDlnaCastRoute(device: device).routeId] = device.device }
        return DlnaRouteSnapshot(routes: routes, ssdpCache: cache)
    }

    static func resolveDlnaRouteSelection(routeId: String, ssdpCache: [String: DlnaSsdpDevice]) -> DlnaRouteSelection? {
        guard let separator = routeId.firstIndex(of: ":") else { return nil }
        let prefix = String(routeId[..<separator])
        let suffix = String(routeId[routeId.index(after: separator)...])
        if suffix.isEmpty { return nil }
        guard prefix == "ssdp", let device = ssdpCache[routeId] else { return nil }
        return .ssdp(device)
    }
}