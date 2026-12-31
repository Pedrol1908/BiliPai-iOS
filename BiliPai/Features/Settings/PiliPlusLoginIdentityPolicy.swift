import Foundation
import CryptoKit

/// 上游 PiliPlusLoginIdentityPolicy.kt 的 Swift 对照：Android-HD 登录身份 buvid/deviceId 生成与随机串。
struct PiliPlusLoginIdentity: Equatable {
    let buvid: String
    let deviceId: String
}

enum PiliPlusLoginIdentityPolicy {
    static func createPiliPlusLoginIdentity(now: Date = Date(), calendar: Calendar = .current) -> PiliPlusLoginIdentity {
        let buvidSeed = (0..<16).map { _ in UInt8.random(in: 0...255) }
        let buvidDigest = md5Hex(buvidSeed)
        let chars = Array(buvidDigest)
        let buvid = "XY" + String(chars[2]) + String(chars[12]) + String(chars[22]) + buvidDigest

        let components = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: now)
        let year = components.year ?? 0
        let month = components.month ?? 0
        let day = components.day ?? 0
        let hour = components.hour ?? 0
        let minute = components.minute ?? 0
        let second = components.second ?? 0
        var deviceBytes: [UInt8] = (0..<16).map { _ in UInt8.random(in: 0...255) }
        deviceBytes.append(toBcd(year / 100))
        deviceBytes.append(toBcd(year % 100))
        deviceBytes.append(toBcd(month))
        deviceBytes.append(toBcd(day))
        deviceBytes.append(toBcd(hour))
        deviceBytes.append(toBcd(minute))
        deviceBytes.append(toBcd(second))
        deviceBytes.append(contentsOf: (0..<8).map { _ in UInt8.random(in: 0...255) })
        let sum = deviceBytes.reduce(0) { ($0 + Int($1)) & 0xFF }
        let deviceId = md5Hex(deviceBytes) + String(format: "%02x", sum)
        return PiliPlusLoginIdentity(buvid: buvid, deviceId: deviceId)
    }

    static func createPiliPlusRandomString(length: Int) -> String {
        let characters = Array("0123456789abcdefghijklmnopqrstuvwxyz")
        if length <= 0 { return "" }
        return String((0..<length).map { _ in characters.randomElement() ?? "0" })
    }

    private static func toBcd(_ value: Int) -> UInt8 {
        UInt8(((value / 10) << 4) | (value % 10))
    }

    private static func md5Hex(_ bytes: [UInt8]) -> String {
        Insecure.MD5.hash(data: Data(bytes)).map { String(format: "%02x", $0) }.joined()
    }
}