import Foundation

/// 上游 plugin/googlecast/GoogleCastRouteManager.kt 的 Swift 对照：Google Cast 路由发现（8000ms 主动扫描窗口、API≥37 需原始局域网访问才可发现、回调标志 REQUEST_DISCOVERY|PERFORM_ACTIVE_SCAN、路由映射 routeId/name/description/deviceType/默认或蓝牙 A2DP 标记/cast 类别支持、按 routeId 去重）。
let GOOGLE_CAST_ROUTER_TAG = "GoogleCastRouteManager"
let GOOGLE_CAST_ACTIVE_SCAN_WINDOW_MS: Int64 = 8000
let GOOGLE_CAST_BLUETOOTH_A2DP_DEVICE_TYPE = 3

struct GoogleCastRouteSourceSpec: Equatable {
    let routeId: String
    let name: String
    let description: String
    let deviceType: Int
    let isDefault: Bool
    let supportsCastCategory: Bool
}

struct CastPluginRouteSpec: Equatable {
    let routeId: String
    let name: String
    let description: String
    let deviceType: Int
    let isDefaultOrBluetooth: Bool
    let supportsCastCategory: Bool
}

struct GoogleCastDiscoveryStateSpec: Equatable {
    var routes: [CastPluginRouteSpec] = []
    var isDiscovering: Bool = false
}

func shouldStartGoogleCastDiscoverySpec(sdkInt: Int, hasRawLocalNetworkAccess: Bool) -> Bool {
    !(sdkInt >= 37 && !hasRawLocalNetworkAccess)
}

func resolveCastPluginRouteSpec(_ route: GoogleCastRouteSourceSpec) -> CastPluginRouteSpec {
    CastPluginRouteSpec(routeId: route.routeId, name: route.name, description: route.description, deviceType: route.deviceType, isDefaultOrBluetooth: route.isDefault || route.deviceType == GOOGLE_CAST_BLUETOOTH_A2DP_DEVICE_TYPE, supportsCastCategory: route.supportsCastCategory)
}

func resolveGoogleCastRoutesSpec(_ sources: [GoogleCastRouteSourceSpec]) -> [CastPluginRouteSpec] {
    var seen = Set<String>()
    var out: [CastPluginRouteSpec] = []
    for source in sources {
        let mapped = resolveCastPluginRouteSpec(source)
        if seen.insert(mapped.routeId).inserted { out.append(mapped) }
    }
    return out
}

func resolveGoogleCastDiscoveryEndStateSpec(_ state: GoogleCastDiscoveryStateSpec) -> GoogleCastDiscoveryStateSpec {
    var next = state
    next.isDiscovering = false
    return next
}

func resolveGoogleCastStopDiscoveryStateSpec(_ state: GoogleCastDiscoveryStateSpec) -> GoogleCastDiscoveryStateSpec {
    var next = state
    next.isDiscovering = false
    return next
}