import Foundation

/// 上游 IdUtils.kt 的 Swift 对照：Bilibili AV/BV 号互转与规范 BV 号解析。
enum BiliIdUtils {
    private static let xorCode: Int64 = 23442827791579
    private static let maskCode: Int64 = 2251799813685247
    private static let maxAid: Int64 = 1 << 51
    private static let base: Int64 = 58
    private static let data: [Character] = Array("FcwAPNKTMug3GV5Lj7EJnHpWsx4tb8haYeviqBz6rkCy12mUSDQX9RdoZf")

    private static func swap(_ chars: inout [Character], _ i: Int, _ j: Int) {
        let temp = chars[i]
        chars[i] = chars[j]
        chars[j] = temp
    }

    static func av2bv(aid: Int64) -> String {
        if aid <= 0 { return "" }
        var chars = Array("000000000000")
        chars[0] = "B"; chars[1] = "V"; chars[2] = "1"
        var bvIndex = chars.count - 1
        var tmp = (maxAid | aid) ^ xorCode
        while tmp > 0 {
            chars[bvIndex] = data[Int(tmp % base)]
            bvIndex -= 1
            tmp /= base
        }
        swap(&chars, 3, 9)
        swap(&chars, 4, 7)
        return String(chars)
    }

    static func bv2av(_ bvid: String) -> Int64 {
        if bvid.count < 12 || !bvid.lowercased().hasPrefix("bv1") { return 0 }
        var chars = Array(bvid)
        swap(&chars, 3, 9)
        swap(&chars, 4, 7)
        var tmp: Int64 = 0
        for index in 3..<chars.count {
            guard let idx = data.firstIndex(of: chars[index]) else { return 0 }
            tmp = tmp * base + Int64(idx)
        }
        return (tmp & maskCode) ^ xorCode
    }

    static func resolveCanonicalBvid(rawBvid: String, fallbackAid: Int64 = 0) -> String? {
        let trimmed = rawBvid.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.contains(":") { return nil }
        if trimmed.lowercased().hasPrefix("bv") && trimmed.count >= 12 {
            return trimmed.hasPrefix("BV") ? trimmed : "BV" + String(trimmed.dropFirst(2))
        }
        var parsedAid: Int64? = nil
        if trimmed.lowercased().hasPrefix("av") { parsedAid = Int64(String(trimmed.dropFirst(2))) }
        else if !trimmed.isEmpty && trimmed.allSatisfy({ $0.isNumber }) { parsedAid = Int64(trimmed) }
        if let aid = parsedAid, aid > 0 { return av2bv(aid: aid) }
        if fallbackAid > 0 { return av2bv(aid: fallbackAid) }
        return nil
    }
}