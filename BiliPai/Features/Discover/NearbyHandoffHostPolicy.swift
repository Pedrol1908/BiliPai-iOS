import Foundation

/// 上游 nearby/NearbyHandoffHost.kt 的 Swift 对照：附近接力宿主（飞行条目 incoming = 方向非 OUTGOING、可选控制器存在才显示顶栏入口与在线状态点）。
struct NearbyFlightSpec: Equatable {
    var videoContentKey: String
    var direction: String
    var peerName: String = ""

    var incoming: Bool { direction != "OUTGOING" }
}

func shouldShowNearbyTopBarEntrySpec(hasController: Bool, hasConnectedTrustedDevice: Bool) -> Bool {
    hasController && hasConnectedTrustedDevice
}

func resolveNearbyHandoffHostSpec(controllerAvailable: Bool, connectedTrustedCount: Int, hasPendingFlight: Bool) -> (showsTopBarEntry: Bool, showsOnlineDot: Bool, showsFlightOverlay: Bool) {
    (showsTopBarEntry: controllerAvailable, showsOnlineDot: controllerAvailable && connectedTrustedCount > 0, showsFlightOverlay: controllerAvailable && hasPendingFlight)
}