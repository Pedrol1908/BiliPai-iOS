import Foundation

/// 上游 nearby/NearbyProtocol.kt 的 Swift 对照：设备接力协议常量（服务 _bilipai._tcp.、端口 39327、版本 3、媒体类型 video/bangumi/live 与设备形态 phone/tablet/tv）。
let NEARBY_TITLE = "设备接力"
let NEARBY_SERVICE = "_bilipai._tcp."
let NEARBY_PORT = 39327
let NEARBY_PROTOCOL_VERSION = 3
let NEARBY_MEDIA_TYPES = ["video", "bangumi", "live"]
let NEARBY_DEVICE_FORM_FACTORS = ["phone", "tablet", "tv"]

struct NearbyProtocolHelloSpec: Equatable {
    var protocolVersion: Int = NEARBY_PROTOCOL_VERSION
    var deviceFormFactor: String
    var deviceName: String
    var pin: String
    var port: Int = NEARBY_PORT
}

func isCompatibleNearbyProtocol(version: Int) -> Bool { version == NEARBY_PROTOCOL_VERSION }

func resolveNearbyProtocolHelloSpec(deviceFormFactor: String, deviceName: String, pin: String) -> NearbyProtocolHelloSpec? {
    let form = NEARBY_DEVICE_FORM_FACTORS.contains(deviceFormFactor) ? deviceFormFactor : "phone"
    let trimmedPin = pin.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmedPin.isEmpty { return nil }
    return NearbyProtocolHelloSpec(deviceFormFactor: form, deviceName: deviceName, pin: trimmedPin)
}

func isSupportedNearbyMediaType(_ kind: String) -> Bool { NEARBY_MEDIA_TYPES.contains(kind) }