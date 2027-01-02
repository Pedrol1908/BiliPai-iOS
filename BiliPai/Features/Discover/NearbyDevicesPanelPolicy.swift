import Foundation

/// 上游 nearby/NearbyDevicesPanel.kt 的 Swift 对照：附近设备面板（在线设备分区、传输卡片、飞行中卡片与浮层状态）。
struct NearbyDevicesPanelSpec: Equatable {
    var onlineDeviceCount: Int
    var activeTransferCount: Int
    var activeFlightCount: Int
    var showsEmptyState: Bool
    var showsFlightOverlay: Bool
}

func resolveNearbyDevicesPanelSpec(onlineDeviceCount: Int, activeTransferCount: Int, activeFlightCount: Int) -> NearbyDevicesPanelSpec {
    NearbyDevicesPanelSpec(onlineDeviceCount: max(onlineDeviceCount, 0), activeTransferCount: max(activeTransferCount, 0), activeFlightCount: max(activeFlightCount, 0), showsEmptyState: onlineDeviceCount == 0 && activeTransferCount == 0 && activeFlightCount == 0, showsFlightOverlay: activeFlightCount > 0)
}