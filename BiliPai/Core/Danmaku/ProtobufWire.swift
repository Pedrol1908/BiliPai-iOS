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

// MARK: - Protobuf 写入与字段解析（供 gRPC 请求/响应使用）
extension ProtobufReader {
    mutating func readRaw(_ count: Int) -> Data {
        let start = offset
        let end = min(offset + max(0, count), data.count)
        offset = end
        guard end > start else { return Data() }
        let from = data.index(data.startIndex, offsetBy: start)
        let to = data.index(data.startIndex, offsetBy: end)
        return Data(data[from..<to])
    }

    mutating func readField(_ field: (number: Int, wire: Int)) -> ProtobufField {
        switch field.wire {
        case 0:
            return ProtobufField(number: field.number, wire: 0, varint: readVarint() ?? 0, bytes: Data())
        case 2:
            return ProtobufField(number: field.number, wire: 2, varint: 0, bytes: readBytes() ?? Data())
        case 1, 5:
            let count = field.wire == 1 ? 8 : 4
            return ProtobufField(number: field.number, wire: field.wire, varint: 0, bytes: readRaw(count))
        default:
            skip(wire: field.wire)
            return ProtobufField(number: field.number, wire: field.wire, varint: 0, bytes: Data())
        }
    }
}

struct ProtobufField {
    let number: Int
    let wire: Int
    let varint: UInt64
    let bytes: Data
}

struct ProtobufWriter {
    private(set) var data = Data()

    private mutating func writeVarint(_ value: UInt64) {
        var v = value
        while v >= 0x80 {
            data.append(UInt8((v & 0x7f) | 0x80))
            v >>= 7
        }
        data.append(UInt8(v))
    }

    private mutating func tag(_ field: Int, _ wire: Int) {
        writeVarint(UInt64((field << 3) | wire))
    }

    mutating func int32(_ field: Int, _ value: Int) {
        tag(field, 0)
        writeVarint(UInt64(bitPattern: Int64(value)))
    }

    mutating func int64(_ field: Int, _ value: Int64) {
        tag(field, 0)
        writeVarint(UInt64(bitPattern: value))
    }

    /// packed repeated int64（length-delimited 内连续 varint）
    mutating func packedInt64(_ field: Int, _ values: [Int64]) {
        var packed = Data()
        for value in values {
            var v = UInt64(bitPattern: value)
            while v >= 0x80 {
                packed.append(UInt8((v & 0x7f) | 0x80))
                v >>= 7
            }
            packed.append(UInt8(v))
        }
        bytes(field, packed)
    }

    mutating func string(_ field: Int, _ value: String) {
        let bytes = Data(value.utf8)
        tag(field, 2)
        writeVarint(UInt64(bytes.count))
        data.append(bytes)
    }

    mutating func bytes(_ field: Int, _ value: Data) {
        tag(field, 2)
        writeVarint(UInt64(value.count))
        data.append(value)
    }

    mutating func message(_ field: Int, _ build: (inout ProtobufWriter) -> Void) {
        var nested = ProtobufWriter()
        build(&nested)
        bytes(field, nested.data)
    }

    static func message(_ build: (inout ProtobufWriter) -> Void) -> Data {
        var writer = ProtobufWriter()
        build(&writer)
        return writer.data
    }
}

enum ProtobufMessage {
    static func fields(_ data: Data) -> [ProtobufField] {
        var reader = ProtobufReader(data)
        var out: [ProtobufField] = []
        while let field = reader.nextField() {
            out.append(reader.readField(field))
        }
        return out
    }
}

extension Array where Element == ProtobufField {
    func pbNumber(_ number: Int) -> Int64 {
        Int64(bitPattern: first(where: { $0.number == number })?.varint ?? 0)
    }

    func pbText(_ number: Int) -> String {
        guard let field = first(where: { $0.number == number }) else { return "" }
        return String(data: field.bytes, encoding: .utf8) ?? ""
    }

    func pbMessage(_ number: Int) -> [ProtobufField] {
        guard let field = first(where: { $0.number == number }) else { return [] }
        return ProtobufMessage.fields(field.bytes)
    }

    func pbMessages(_ number: Int) -> [[ProtobufField]] {
        filter { $0.number == number }.map { ProtobufMessage.fields($0.bytes) }
    }
}