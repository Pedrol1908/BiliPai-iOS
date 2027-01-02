import Foundation

/// 上游 nearby/NearbyHandoffRuntime.kt 的 Swift 对照：附近设备接力运行时（Android 37+ 且 targetSdk 37 需本地网络权限；应用级单会话共享端口；持久化开关与连接数状态）。
struct NearbyHandoffStatusSpec: Equatable {
    var enabled: Bool = false
    var connectedCount: Int = 0
    var needsLocalNetworkPermission: Bool
    var canAcceptConnections: Bool
}

func needsNearbyLocalNetworkPermission(sdkInt: Int, targetSdkInt: Int, hasRawLocalNetworkAccess: Bool) -> Bool {
    sdkInt >= 37 && targetSdkInt >= 37 && !hasRawLocalNetworkAccess
}

func resolveNearbyHandoffStatusSpec(enabled: Bool, connectedCount: Int, sdkInt: Int, targetSdkInt: Int, hasRawLocalNetworkAccess: Bool) -> NearbyHandoffStatusSpec {
    let needs = needsNearbyLocalNetworkPermission(sdkInt: sdkInt, targetSdkInt: targetSdkInt, hasRawLocalNetworkAccess: hasRawLocalNetworkAccess)
    return NearbyHandoffStatusSpec(enabled: enabled, connectedCount: max(connectedCount, 0), needsLocalNetworkPermission: needs, canAcceptConnections: enabled && !needs)
}

func shouldShareSingleNearbySessionAcrossActivities() -> Bool { true }
func shouldPersistNearbyHandoffToggle() -> Bool { true }