import Foundation

/// 上游 cast/BiliPaiMediaRoute2ProviderService.kt 的 Swift 对照：系统媒体路由提供者（附近设备映射为 MediaRoute2 路由、发现偏好、会话创建与 SDK 30+ 门槛）。
struct MediaRoute2ProviderServiceSpec: Equatable {
    var supported: Bool
    var routeIds: [String]
    var discovering: Bool
    var sessionCount: Int
    var playbackStateSynced: Bool
    var timeoutMs: Int64 = 3000
}

func resolveMediaRoute2ProviderServiceSpec(sdkInt: Int, nearbyDevices: [(id: String, name: String)], discovering: Bool, sessionCount: Int) -> MediaRoute2ProviderServiceSpec {
    let supported = sdkInt >= 30
    let routes = supported ? nearbyDevices.map { "nearby:\($0.id)" } : []
    return MediaRoute2ProviderServiceSpec(supported: supported, routeIds: routes, discovering: discovering && supported, sessionCount: max(sessionCount, 0), playbackStateSynced: supported && sessionCount > 0)
}

func shouldCreateMediaRoute2Session(routeId: String, supported: Bool) -> Bool { supported && !routeId.isEmpty }