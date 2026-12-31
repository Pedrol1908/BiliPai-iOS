import Foundation

/// 上游 PiliPlusLoginIdentityStore.kt 的 Swift 对照：buvid 本地持久化与 deviceId 进程级缓存。
enum PiliPlusLoginIdentityStore {
    private static let preferencesName = "piliplus_login_identity"
    private static let keyBuvid = "buvid"
    private static let buvidPattern = "^XY[0-9a-f]{35}$"
    private static var processDeviceId: String? = nil

    private static var defaults: UserDefaults {
        UserDefaults(suiteName: preferencesName) ?? .standard
    }

    private static func isValidBuvid(_ value: String) -> Bool {
        value.range(of: buvidPattern, options: .regularExpression) != nil
    }

    static func get() -> PiliPlusLoginIdentity {
        let storedBuvid = defaults.string(forKey: keyBuvid).flatMap { isValidBuvid($0) ? $0 : nil }
        let generated = PiliPlusLoginIdentityPolicy.createPiliPlusLoginIdentity()
        let buvid: String
        if let stored = storedBuvid {
            buvid = stored
        } else {
            buvid = generated.buvid
            defaults.set(buvid, forKey: keyBuvid)
        }
        let deviceId: String
        if let cached = processDeviceId {
            deviceId = cached
        } else {
            deviceId = generated.deviceId
            processDeviceId = deviceId
        }
        return PiliPlusLoginIdentity(buvid: buvid, deviceId: deviceId)
    }
}