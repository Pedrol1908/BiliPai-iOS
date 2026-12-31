import Foundation

/// 上游 BiliPaiTransferChunks.kt 的 Swift 对照：设备间传输二维码分块编解码。
struct BiliPaiTransferChunk: Equatable {
    let transferId: String
    let index: Int
    let total: Int
    let data: String
}

enum BiliPaiTransferError: Error, LocalizedError, Equatable {
    case tooLarge
    var errorDescription: String? { "传输内容过大，请减少所选设置或插件后重试" }
}

enum BiliPaiTransferChunks {
    private static let prefix = "bilipai://transfer/chunk?"
    private static let preferredChunkData = 760
    private static let maxChunkData = 1_500
    private static let maxChunks = 128

    private static func base64URLEncode(_ data: Data) -> String {
        data.base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }

    private static func base64URLDecode(_ encoded: String) -> Data? {
        var value = encoded.replacingOccurrences(of: "-", with: "+").replacingOccurrences(of: "_", with: "/")
        let remainder = value.count % 4
        if remainder > 0 { value += String(repeating: "=", count: 4 - remainder) }
        return Data(base64Encoded: value)
    }

    static func split(transferId: String, envelope: String) throws -> [String] {
        let encoded = base64URLEncode(Data(envelope.utf8))
        let preferredTotal = (encoded.count + preferredChunkData - 1) / preferredChunkData
        let chunkSize: Int
        if preferredTotal <= maxChunks {
            chunkSize = preferredChunkData
        } else {
            chunkSize = max((encoded.count + maxChunks - 1) / maxChunks, preferredChunkData)
        }
        guard chunkSize <= maxChunkData else { throw BiliPaiTransferError.tooLarge }
        let total = (encoded.count + chunkSize - 1) / chunkSize
        guard (1...maxChunks).contains(total) else { throw BiliPaiTransferError.tooLarge }
        return (0..<total).map { index in
            let start = index * chunkSize
            let end = min(start + chunkSize, encoded.count)
            let startIndex = encoded.index(encoded.startIndex, offsetBy: start)
            let endIndex = encoded.index(encoded.startIndex, offsetBy: end)
            return "\(prefix)id=\(transferId)&i=\(index)&n=\(total)&d=\(encoded[startIndex..<endIndex])"
        }
    }

    static func parse(_ raw: String) -> BiliPaiTransferChunk? {
        guard raw.hasPrefix(prefix), raw.count <= 2_400 else { return nil }
        let query = String(raw.dropFirst(prefix.count))
        var values: [String: String] = [:]
        for segment in query.split(separator: "&") {
            let parts = segment.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)
            if parts.count == 2 { values[String(parts[0])] = String(parts[1]) }
        }
        guard let index = Int(values["i"] ?? ""), let total = Int(values["n"] ?? "") else { return nil }
        guard let id = values["id"], !id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        guard (1...128).contains(total), (0..<total).contains(index) else { return nil }
        guard let data = values["d"], !data.isEmpty, data.count <= maxChunkData else { return nil }
        return BiliPaiTransferChunk(transferId: id, index: index, total: total, data: data)
    }

    static func join(_ chunks: [BiliPaiTransferChunk]) -> String? {
        guard let first = chunks.first else { return nil }
        guard chunks.count == first.total else { return nil }
        guard chunks.allSatisfy({ $0.transferId == first.transferId && $0.total == first.total }) else { return nil }
        var encoded = ""
        for index in 0..<first.total {
            guard let chunk = chunks.first(where: { $0.index == index }) else { return nil }
            encoded += chunk.data
        }
        guard let data = base64URLDecode(encoded) else { return nil }
        return String(data: data, encoding: .utf8)
    }
}
