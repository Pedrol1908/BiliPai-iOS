import Foundation

/// 上游 GoogleCastRoutePolicy.kt 的 Swift 对照：过滤默认/蓝牙/不支持投屏路由并生成插件路由。
struct CastPluginRoute: Equatable { let routeId: String; let name: String; let description: String? }

enum GoogleCastRoutePolicy {
    static func toCastPluginRoute(routeId: String, name: String, description: String?, deviceType: Int, isDefaultOrBluetooth: Bool, supportsCastCategory: Bool) -> CastPluginRoute? {
        if isDefaultOrBluetooth || !supportsCastCategory { return nil }
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return CastPluginRoute(routeId: routeId, name: trimmed.isEmpty ? "Unknown Device" : name, description: description)
    }
}