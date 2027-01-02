import Foundation

/// 上游 nearby/NearbySession.kt 的 Swift 对照：附近接力会话（设备名清洗：回车/换行/制表符转空格、trim、截断 24 字；偏好 nearby_trusted_devices_v1；默认名取设备型号 40 字）。
let NEARBY_TRUSTED_DEVICES_PREFS_NAME = "nearby_trusted_devices_v1"
let NEARBY_DEVICE_NAME_MAX_CHARS = 24
let NEARBY_DEFAULT_MODEL_MAX_CHARS = 40

func sanitizeNearbyDeviceName(_ raw: String?) -> String {
    var value = raw ?? ""
    value = value.replacingOccurrences(of: "[\r\n\t]+", with: " ", options: .regularExpression)
    value = value.trimmingCharacters(in: .whitespacesAndNewlines)
    return String(value.prefix(NEARBY_DEVICE_NAME_MAX_CHARS))
}

struct NearbySessionSpec: Equatable {
    var enabled: Bool
    var autoAcceptTrusted: Bool
    var customDeviceName: String
    var effectiveDeviceName: String
}

func resolveNearbySessionSpec(enabled: Bool, autoAcceptTrusted: Bool, customDeviceName: String, deviceModel: String) -> NearbySessionSpec {
    let sanitized = sanitizeNearbyDeviceName(customDeviceName)
    let effective = sanitized.isEmpty ? String(deviceModel.prefix(NEARBY_DEFAULT_MODEL_MAX_CHARS)) : sanitized
    return NearbySessionSpec(enabled: enabled, autoAcceptTrusted: autoAcceptTrusted, customDeviceName: sanitized, effectiveDeviceName: effective)
}