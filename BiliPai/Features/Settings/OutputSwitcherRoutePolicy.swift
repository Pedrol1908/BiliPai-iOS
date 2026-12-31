import Foundation

/// 上游 OutputSwitcherRoutePolicy.kt 的 Swift 对照：DLNA/近场路由 ID、设备类型、发现门控与失败原因。
let FEATURE_BILIPAI_DLNA_CAST = "com.android.purebilibili.route.FEATURE_DLNA_CAST"
let FEATURE_BILIPAI_NEARBY_HANDOFF = "com.android.purebilibili.route.FEATURE_NEARBY_HANDOFF"
let ROUTE_ID_PREFIX_DLNA = "dlna:"
let ROUTE_ID_PREFIX_NEARBY = "nearby:"

enum NearbyDeviceFormFactor: Equatable {
    case tv, tablet, phone
}

enum OutputSwitcherRouteTarget: Equatable {
    case dlna(usn: String, location: String, friendlyName: String)
    case nearby(pin: String, deviceName: String)
}

enum OutputSwitcherErrorKind: Equatable {
    case routeNotAvailable, networkError, rejected
}

enum OutputSwitcherRoutePolicy {
    private static let remoteTvType = 2
    private static let remoteSpeakerType = 3
    private static let remoteTabletType = 4
    private static let reasonRejected = 1
    private static let reasonNetworkError = 2
    private static let reasonRouteNotAvailable = 3

    static func buildDlnaRouteId(usn: String) -> String { ROUTE_ID_PREFIX_DLNA + usn.trimmingCharacters(in: .whitespacesAndNewlines) }
    static func buildNearbyRouteId(pin: String) -> String { ROUTE_ID_PREFIX_NEARBY + pin.trimmingCharacters(in: .whitespacesAndNewlines) }

    static func parseOutputSwitcherRouteId(routeId: String, dlnaLookup: (String) -> OutputSwitcherRouteTarget?, nearbyLookup: (String) -> OutputSwitcherRouteTarget?) -> OutputSwitcherRouteTarget? {
        if routeId.hasPrefix(ROUTE_ID_PREFIX_DLNA) { return dlnaLookup(String(routeId.dropFirst(ROUTE_ID_PREFIX_DLNA.count))) }
        if routeId.hasPrefix(ROUTE_ID_PREFIX_NEARBY) { return nearbyLookup(String(routeId.dropFirst(ROUTE_ID_PREFIX_NEARBY.count))) }
        return nil
    }

    static func resolveNearbyRouteDeviceType(formFactor: NearbyDeviceFormFactor, sdkInt: Int = 34) -> Int {
        if sdkInt < 30 { return 0 }
        switch formFactor {
        case .tv: return remoteTvType
        case .tablet: return sdkInt >= 34 ? remoteTabletType : remoteSpeakerType
        case .phone: return remoteSpeakerType
        }
    }

    static func shouldDiscoverOutputSwitcherRoutes(preferredFeatures: [String], hasLocalNetworkPermission: Bool) -> Bool {
        if !hasLocalNetworkPermission || preferredFeatures.isEmpty { return false }
        let supported = Set([
            FEATURE_BILIPAI_DLNA_CAST,
            FEATURE_BILIPAI_NEARBY_HANDOFF,
            "android.media.route.feature.REMOTE_PLAYBACK",
            "android.media.route.feature.REMOTE_AUDIO_PLAYBACK",
            "android.media.route.feature.REMOTE_VIDEO_PLAYBACK"
        ])
        return preferredFeatures.contains { supported.contains($0) }
    }

    static func resolveOutputSwitcherFailureReason(error: OutputSwitcherErrorKind?, sdkInt: Int = 34) -> Int {
        if sdkInt < 30 { return 0 }
        switch error {
        case .routeNotAvailable: return reasonRouteNotAvailable
        case .networkError: return reasonNetworkError
        case .rejected, nil: return reasonRejected
        }
    }
}