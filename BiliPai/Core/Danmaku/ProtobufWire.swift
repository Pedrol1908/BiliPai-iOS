import Foundation

struct DanmakuItem: Identifiable {
    let id: Int64
    let progress: Int
    let mode: Int
    let fontSize: Int
    let color: UInt32
    let content: String
}

/// 最小 protobuf wire 读取器：只处理 varint / length-delimited / 固定宽度跳过
struct ProtobufReader {
    private let data: Data
    private var offset = 0

    init(_ data: Data) { self.data = data }

    mutating func nextField() -> (number: Int, wire: Int)? {
        guard let tag = readVarint() else { return nil }
        let number = Int(tag >> 3)
        let wire = Int(tag & 7)
        return number == 0 ? nil : (number, wire)
    }

    mutating func readVarint() -> UInt64? {
        var result: UInt64 = 0
        var shift = 0
        while offset < data.count && shift < 64 {
            let b = data[data.index(data.startIndex, offsetBy: offset)]
            offset += 1
            result |= UInt64(b & 0x7F) << shift
            if b & 0x80 == 0 { return result }
            shift += 7
        }
        return nil
    }

    mutating func readBytes() -> Data? {
        guard let len = readVarint(), len < 1_000_000 else { return nil }
        let count = Int(len)
        guard offset + count <= data.count else { return nil }
        let from = data.index(data.startIndex, offsetBy: offset)
        let to = data.index(from, offsetBy: count)
        let slice = data[from..<to]
        offset += count
        return slice
    }

    mutating func readString() -> String? {
        readBytes().flatMap { String(data: $0, encoding: .utf8) }
    }

    mutating func skip(wire: Int) {
        switch wire {
        case 0: _ = readVarint()
        case 1: advance(8)
        case 2:
            if let len = readVarint() { advance(Int(len)) }
        case 5: advance(4)
        default: break
        }
    }

    private mutating func advance(_ count: Int) {
        offset = min(offset + max(0, count), data.count)
    }
}

enum DanmakuSegmentDecoder {
    static func decode(_ data: Data) -> (items: [DanmakuItem], pageCount: Int) {
        var reader = ProtobufReader(data)
        var items: [DanmakuItem] = []
        var pageCount = 1
        while let field = reader.nextField() {
            switch (field.number, field.wire) {
            case (1, 2):
                if let bytes = reader.readBytes(), let item = parseElem(bytes) { items.append(item) }
            case (2, 0):
                if let v = reader.readVarint() { pageCount = Int(v) }
            default:
                reader.skip(wire: field.wire)
            }
        }
        return (items, max(1, pageCount))
    }

    private static func parseElem(_ data: Data) -> DanmakuItem? {
        var r = ProtobufReader(data)
        var id: Int64 = 0
        var progress = 0
        var mode = 1
        var fontSize = 25
        var color: UInt32 = 0xFFFFFF
        var content = ""
        while let field = r.nextField() {
            switch (field.number, field.wire) {
            case (1, 0): id = Int64(r.readVarint() ?? 0)
            case (2, 0): progress = Int(r.readVarint() ?? 0)
            case (3, 0): mode = Int(r.readVarint() ?? 1)
            case (4, 0): fontSize = Int(r.readVarint() ?? 25)
            case (5, 0): color = UInt32(r.readVarint() ?? 0xFFFFFF)
            case (7, 2): content = r.readString() ?? ""
            default: r.skip(wire: field.wire)
            }
        }
        guard !content.isEmpty else { return nil }
        return DanmakuItem(id: id, progress: progress, mode: mode, fontSize: fontSize, color: color, content: content)
    }
}