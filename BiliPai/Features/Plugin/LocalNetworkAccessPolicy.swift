import Foundation

/// 上游 LocalNetworkAccessPolicy.kt 的 Swift 对照：本地网络权限需求与授权检查。
enum LocalNetworkPermissionRequirement: Equatable { case none, localNetwork, nearbyWifiDevices }

enum LocalNetworkAccessPolicy {
    static func resolvePermissionRequirement(sdkInt: Int = 0) -> LocalNetworkPermissionRequirement {
        if sdkInt >= 37 { return .localNetwork }
        if sdkInt >= 33 { return .nearbyWifiDevices }
        return .none
    }

    static func runtimePermissions(sdkInt: Int = 0) -> [String] {
        switch resolvePermissionRequirement(sdkInt: sdkInt) {
        case .localNetwork: return ["NSLocalNetworkUsageDescription"]
        case .nearbyWifiDevices: return ["NSLocalNetworkUsageDescription"]
        case .none: return []
        }
    }

    static func hasRawLocalNetworkAccess(grantedPermissions: Set<String>, sdkInt: Int = 0) -> Bool {
        let required = runtimePermissions(sdkInt: sdkInt)
        return required.allSatisfy { grantedPermissions.contains($0) }
    }
}