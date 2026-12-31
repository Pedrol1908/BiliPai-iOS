import Foundation
import CryptoKit

/// 上游 livesite/huya/HuyaAnticode.kt 的 Swift 对照：虎牙 anticode 签名参数生成、查询串解析与 32 位旋转。
enum HuyaAnticode {
    static func build(streamName: String, presenterUid: Int64, antiCode: String, nowMillis: Int64, random: Double) -> String {
        let map = parseQuery(antiCode)
        guard let fm = map["fm"] else { return antiCode }
        let ctype = map["ctype"] ?? "huya_pc_exe"
        let platformId = Int(map["t"] ?? "") ?? 0
        let isWap = platformId == 103
        let seqId = presenterUid + nowMillis
        let secretHash = md5Hex("\(seqId)|\(ctype)|\(platformId)")
        let convertUid = rotl64(presenterUid)
        let calcUid = isWap ? presenterUid : convertUid
        let decodedFm = decodeBase64String(fm)
        let secretPrefix = decodedFm.split(separator: "_", maxSplits: 1, omittingEmptySubsequences: false).first.map(String.init) ?? ""
        let wsTime = map["wsTime"] ?? ""
        let secretStr = "\(secretPrefix)_\(calcUid)_\(streamName)_\(secretHash)_\(wsTime)"
        let wsSecret = md5Hex(secretStr)
        let wsTimeLong = Int64(wsTime, radix: 16) ?? 0
        let randomMillis = Int64(random * 1000)
        let ct = (wsTimeLong + randomMillis) * 1000
        let uuid = String((((ct % 10_000_000_000) + randomMillis) * 1000) % 0xffffffff)
        var parts: [(String, String)] = []
        parts.append(("wsSecret", wsSecret))
        parts.append(("wsTime", wsTime))
        parts.append(("seqid", String(seqId)))
        parts.append(("ctype", ctype))
        parts.append(("ver", "1"))
        parts.append(("fs", map["fs"] ?? ""))
        parts.append(("fm", encodeURLComponent(fm)))
        parts.append(("t", String(platformId)))
        if isWap {
            parts.append(("uid", String(presenterUid)))
            parts.append(("uuid", uuid))
        } else {
            parts.append(("u", String(convertUid)))
        }
        return parts.map { "\($0.0)=\($0.1)" }.joined(separator: "&")
    }

    static func parseQuery(_ query: String) -> [String: String] {
        var map: [String: String] = [:]
        if query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return map }
        let body: String
        if let questionIndex = query.firstIndex(of: "?") {
            body = String(query[query.index(after: questionIndex)...])
        } else {
            body = query
        }
        for rawPair in body.split(separator: "&", omittingEmptySubsequences: false) {
            let pair = String(rawPair)
            if pair.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { continue }
            guard let eq = pair.firstIndex(of: "=") else { continue }
            let rawKey = String(pair[pair.startIndex..<eq])
            let rawValue = String(pair[pair.index(after: eq)...])
            let key = decodeURLComponent(rawKey)
            let value = decodeURLComponent(rawValue)
            if !key.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { map[key] = value }
        }
        return map
    }

    private static func decodeURLComponent(_ value: String) -> String {
        let plusReplaced = value.replacingOccurrences(of: "+", with: " ")
        return plusReplaced.removingPercentEncoding ?? plusReplaced
    }

    private static func encodeURLComponent(_ value: String) -> String {
        var allowed = CharacterSet.alphanumerics
        allowed.insert(charactersIn: "-_.*")
        let encoded = value.addingPercentEncoding(withAllowedCharacters: allowed) ?? value
        return encoded.replacingOccurrences(of: "%20", with: "+")
    }

    private static func rotl64(_ value: Int64) -> Int64 {
        let low = value & 0xffffffff
        return ((low << 8) | (low >> 24)) & 0xffffffff
    }

    private static func decodeBase64String(_ value: String) -> String {
        guard let data = Data(base64Encoded: value), let decoded = String(data: data, encoding: .utf8) else { return "" }
        return decoded
    }

    private static func md5Hex(_ input: String) -> String {
        let digest = Insecure.MD5.hash(data: Data(input.utf8))
        return digest.map { String(format: "%02x", $0) }.joined()
    }
}