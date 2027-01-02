import Foundation

/// 上游 plugin/dlna/DlnaCastPlugin.kt 的 Swift 对照：DLNA 投屏内建插件（SSDP 发现、设备广告优先级、可见设备过滤、Android 37+ 本地网络发现要求与路由能力）。
let DLNA_CAST_PLUGIN_ID = "DLNA_CAST"

struct DlnaCastPluginSpec: Equatable {
    var id: String = DLNA_CAST_PLUGIN_ID
    var name: String = "DLNA 投屏"
    var requiresLocalNetworkDiscovery: Bool
    var discoversViaSsdp: Bool = true
    var prefersDeviceAdvertisement: Bool = true
    var routeCount: Int
    var supportsPlaybackState: Bool = true
}

func resolveDlnaCastPluginSpec(sdkInt: Int, visibleDeviceCount: Int) -> DlnaCastPluginSpec {
    DlnaCastPluginSpec(requiresLocalNetworkDiscovery: sdkInt >= 37, routeCount: max(visibleDeviceCount, 0))
}

func resolveDlnaCastDiscoveryRequirement(sdkInt: Int) -> String { sdkInt >= 37 ? "RAW_LOCAL_NETWORK" : "NONE" }
func shouldPreferDlnaSsdpAdvertisement(hasAdvertisement: Bool) -> Bool { hasAdvertisement }