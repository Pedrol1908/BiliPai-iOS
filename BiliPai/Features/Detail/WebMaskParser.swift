import Foundation

/// 上游 video/danmaku/WebMaskParser.kt 的 Swift 对照：WebMask 二进制索引（MASK 头/16 字节条目）与 GZIP 解压后的分块帧流解析。
struct WebMaskChunkIndex: Equatable {
    let startTimeMs: Int64
    let offset: Int
    let endOffset: Int
}

struct WebMaskRawFrame: Equatable {
    let timeMs: Int64
    let svg: String
}

enum WebMaskParser {
    static let headerSize = 16
    static let indexEntrySize = 16
    static let frameHeaderSize = 12
    static let maxChunkCount = 20_000
    static let maxInflatedChunkBytes = 16 * 1024 * 1024
    static let defaultChunkDurationMs: Int64 = 10_000
    static let svgPrefix = "data:image/svg+xml;base64,"

    private static func readInt32BE(_ data: Data, _ offset: Int) -> Int32 {
        let base = data.startIndex + offset
        let b0 = UInt32(data[base])
        let b1 = UInt32(data[base + 1])
        let b2 = UInt32(data[base + 2])
        let b3 = UInt32(data[base + 3])
        return Int32(bitPattern: (b0 << 24) | (b1 << 16) | (b2 << 8) | b3)
    }

    /// 16 字节大端头："MASK" + version + 保留 + count；每条 16 字节：保留 + startTime + 保留 + offset。
    static func parseIndex(_ data: Data) -> [WebMaskChunkIndex] {
        guard data.count >= headerSize, data.prefix(4) == Data("MASK".utf8) else { return [] }
        let version = readInt32BE(data, 4)
        let count = Int(readInt32BE(data, 12))
        guard version == 1, count >= 1, count <= maxChunkCount else { return [] }
        let indexEnd = Int64(headerSize) + Int64(count) * Int64(indexEntrySize)
        guard indexEnd <= Int64(data.count) else { return [] }
        var starts: [Int64] = []
        var offsets: [Int] = []
        starts.reserveCapacity(count)
        offsets.reserveCapacity(count)
        var cursor = headerSize
        for _ in 0..<count {
            let start = Int64(readInt32BE(data, cursor + 4))
            let rawOffset = Int64(readInt32BE(data, cursor + 12))
            cursor += indexEntrySize
            guard rawOffset >= indexEnd && rawOffset <= Int64(data.count) else { return [] }
            starts.append(max(start, 0))
            offsets.append(Int(rawOffset))
        }
        if offsets.count > 1 {
            for i in 0..<(offsets.count - 1) where offsets[i] >= offsets[i + 1] { return [] }
        }
        return (0..<count).map { index in
            WebMaskChunkIndex(startTimeMs: starts[index], offset: offsets[index], endOffset: index + 1 < count ? offsets[index + 1] : data.count)
        }
    }

    /// 每帧由 12 字节大端头（4B dataLength + 4B reserved + 4B timeMs）后接 dataLength 字节 UTF-8 SVG payload 组成。
    static func parseChunkFrames(_ inflated: Data) -> [WebMaskRawFrame] {
        guard inflated.count > frameHeaderSize else { return [] }
        var frames: [WebMaskRawFrame] = []
        var cursor = 0
        while cursor + frameHeaderSize <= inflated.count {
            let dataLength = Int(readInt32BE(inflated, cursor))
            let timeMs = Int64(readInt32BE(inflated, cursor + 8))
            let payloadStart = cursor + frameHeaderSize
            let payloadEnd = Int64(payloadStart) + Int64(dataLength)
            if dataLength <= 0 || payloadEnd > Int64(inflated.count) { break }
            if let svg = decodeSvgPayloadBytes(inflated, start: payloadStart, end: Int(payloadEnd)) {
                frames.append(WebMaskRawFrame(timeMs: max(timeMs, 0), svg: svg))
            }
            cursor = Int(payloadEnd)
        }
        return frames
    }

    private static func decodeSvgPayloadBytes(_ data: Data, start: Int, end: Int) -> String? {
        guard end > start else { return nil }
        let slice = data.subdata(in: (data.startIndex + start)..<(data.startIndex + end))
        let prefixBytes = Array(svgPrefix.utf8)
        if slice.count > prefixBytes.count && Array(slice.prefix(prefixBytes.count)) == prefixBytes {
            let base64Body = String(decoding: slice.dropFirst(prefixBytes.count), as: UTF8.self)
            guard let decoded = Data(base64Encoded: base64Body), let text = String(data: decoded, encoding: .utf8) else { return nil }
            let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? nil : trimmed
        }
        guard let text = String(data: slice, encoding: .utf8) else { return nil }
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.lowercased().hasPrefix("<svg") ? trimmed : nil
    }
}