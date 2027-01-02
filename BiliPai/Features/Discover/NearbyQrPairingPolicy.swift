import Foundation

/// 上游 nearby/NearbyQrPairing.kt 的 Swift 对照：附近设备二维码配对（载荷含名/类型/端口/主机/PIN 与有效期；复制、关闭与方形二维码）。
struct NearbyQrPairingPayloadSpec: Equatable {
    var name: String
    var deviceType: String
    var host: String?
    var port: Int
    var pin: String
    var expiresAtMillis: Int64
    var qrAspectRatioSquare: Bool = true
    var canCopy: Bool = true
}

func resolveNearbyQrPairingPayloadSpec(name: String, deviceType: String, host: String?, port: Int, pin: String, expiresAtMillis: Int64) -> NearbyQrPairingPayloadSpec? {
    let trimmedPin = pin.trimmingCharacters(in: .whitespacesAndNewlines)
    let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmedPin.isEmpty || trimmedName.isEmpty || !(1...65535).contains(port) { return nil }
    return NearbyQrPairingPayloadSpec(name: trimmedName, deviceType: deviceType, host: host?.isEmpty == true ? nil : host, port: port, pin: trimmedPin, expiresAtMillis: expiresAtMillis)
}

func isNearbyQrPairingPayloadExpired(_ payload: NearbyQrPairingPayloadSpec, nowMs: Int64) -> Bool { payload.expiresAtMillis <= nowMs }
func shouldFinalizeNearbyQrPairingOnClose() -> Bool { true }