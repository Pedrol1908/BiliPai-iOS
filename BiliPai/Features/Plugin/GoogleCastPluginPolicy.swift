import Foundation

/// 上游 plugin/googlecast/GoogleCastPlugin.kt 的 Swift 对照：Google Cast 内建插件（Android 37+ 需要本地网络发现权限声明；能力清单与投屏描述）。
enum GoogleCastDiscoveryRequirement: String, Equatable { case rawLocalNetwork = "RAW_LOCAL_NETWORK", none = "NONE" }

func resolveGoogleCastDiscoveryRequirement(sdkInt: Int) -> GoogleCastDiscoveryRequirement {
    sdkInt >= 37 ? .rawLocalNetwork : .none
}

struct GoogleCastPluginSpec: Equatable {
    var id: String = "GOOGLE_CAST"
    var name: String = "Google Cast"
    var description: String = "将视频投屏到电视或音箱"
    var discoveryRequirement: GoogleCastDiscoveryRequirement
    var isBuiltinPlugin: Bool = true
}

func resolveGoogleCastPluginSpec(sdkInt: Int) -> GoogleCastPluginSpec {
    GoogleCastPluginSpec(discoveryRequirement: resolveGoogleCastDiscoveryRequirement(sdkInt: sdkInt))
}