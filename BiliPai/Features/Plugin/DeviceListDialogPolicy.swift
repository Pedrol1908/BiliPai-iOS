import Foundation

/// 上游 cast/DeviceListDialog.kt 的 Swift 对照：投屏设备列表弹窗（多插件路由汇总、发现权限门槛、刷新/空态、连接中与选择设备）。
struct CastDeviceRouteSpec: Equatable {
    var id: String
    var name: String
    var pluginId: String
    var isConnected: Bool
}

struct DeviceListDialogSpec: Equatable {
    var visible: Bool
    var routes: [CastDeviceRouteSpec]
    var isDiscovering: Bool
    var requiresLocalNetworkPermission: Bool
    var selectedRouteId: String?
    var errorMessage: String?
    var canRefresh: Bool
}

func resolveDeviceListDialogSpec(visible: Bool, routes: [(id: String, name: String, pluginId: String, isConnected: Bool)], isDiscovering: Bool, requiresPermission: Bool, selectedRouteId: String?, errorMessage: String?) -> DeviceListDialogSpec {
    let specs = routes.map { CastDeviceRouteSpec(id: $0.id, name: $0.name, pluginId: $0.pluginId, isConnected: $0.isConnected) }
    let trimmed = errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return DeviceListDialogSpec(visible: visible, routes: specs, isDiscovering: isDiscovering, requiresLocalNetworkPermission: requiresPermission, selectedRouteId: selectedRouteId, errorMessage: trimmed.isEmpty ? nil : trimmed, canRefresh: !isDiscovering && !requiresPermission)
}

func shouldConnectCastDevice(isConnected: Bool, routeId: String) -> Bool { !isConnected && !routeId.isEmpty }