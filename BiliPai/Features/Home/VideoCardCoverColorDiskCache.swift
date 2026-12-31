import Foundation

/// 上游 VideoCardCoverColorDiskCache.kt 的 Swift 对照：封面代表色 FNV-1a 哈希、BPCC v2 二进制编解码与 LRU 文件缓存。
private let COVER_COLOR_CACHE_MAGIC: UInt32 = 0x42504343
private let COVER_COLOR_CACHE_VERSION: UInt32 = 2
private let COVER_COLOR_HEADER_BYTES = 12
private let COVER_COLOR_ENTRY_BYTES = 12
private let FNV1A_64_OFFSET_BASIS: Int64 = -3750763034362895579
private let FNV1A_64_PRIME: Int64 = 1099511628211
let COVER_COLOR_DISK_MAX_ENTRIES = 1024

func hashCoverColorKey64(_ cacheKey: String) -> Int64 {
    var hash = FNV1A_64_OFFSET_BASIS
    for unit in cacheKey.utf16 {
        let code = Int(unit)
        hash = (hash ^ Int64(code & 0xFF)) &* FNV1A_64_PRIME
        if code > 0xFF { hash = (hash ^ Int64(code >> 8)) &* FNV1A_64_PRIME }
    }
    return hash
}

func encodeCoverColorDiskEntries(_ entries: [(Int64, Int32)]) -> Data {
    var data = Data(capacity: COVER_COLOR_HEADER_BYTES + entries.count * COVER_COLOR_ENTRY_BYTES)
    func appendU32(_ value: UInt32) { withUnsafeBytes(of: value.bigEndian) { data.append(contentsOf: $0) } }
    func appendU64(_ value: UInt64) { withUnsafeBytes(of: value.bigEndian) { data.append(contentsOf: $0) } }
    appendU32(COVER_COLOR_CACHE_MAGIC)
    appendU32(COVER_COLOR_CACHE_VERSION)
    appendU32(UInt32(entries.count))
    for (hash, argb) in entries {
        appendU64(UInt64(bitPattern: hash))
        appendU32(UInt32(bitPattern: argb))
    }
    return data
}

func decodeCoverColorDiskEntries(_ raw: Data, maxEntries: Int = COVER_COLOR_DISK_MAX_ENTRIES) -> [Int64: Int32] {
    var result: [Int64: Int32] = [:]
    if raw.count < COVER_COLOR_HEADER_BYTES { return result }
    let bytes = [UInt8](raw)
    func readU32(_ offset: Int) -> UInt32 { (UInt32(bytes[offset]) << 24) | (UInt32(bytes[offset + 1]) << 16) | (UInt32(bytes[offset + 2]) << 8) | UInt32(bytes[offset + 3]) }
    func readU64(_ offset: Int) -> UInt64 { var value: UInt64 = 0; for i in 0..<8 { value = (value << 8) | UInt64(bytes[offset + i]) }; return value }
    if readU32(0) != COVER_COLOR_CACHE_MAGIC { return result }
    if readU32(4) != COVER_COLOR_CACHE_VERSION { return result }
    let count = Int(bitPattern: UInt(readU32(8)))
    let available = (raw.count - COVER_COLOR_HEADER_BYTES) / COVER_COLOR_ENTRY_BYTES
    let safeCount = min(max(count, 0), min(available, maxEntries))
    for i in 0..<safeCount {
        let base = COVER_COLOR_HEADER_BYTES + i * COVER_COLOR_ENTRY_BYTES
        let hash = Int64(bitPattern: readU64(base))
        let argb = Int32(bitPattern: readU32(base + 8))
        result[hash] = argb
    }
    return result
}

final class VideoCardCoverColorDiskCache {
    private let fileURL: URL?
    private let lock = NSLock()
    private var entries: [Int64: Int32] = [:]
    private var order: [Int64] = []
    private var loaded = false
    private var pendingWrites = 0
    private let maxEntries = COVER_COLOR_DISK_MAX_ENTRIES
    private let flushBatchThreshold = 12

    init(fileURL: URL?) { self.fileURL = fileURL }

    private func touch(_ hash: Int64) {
        order.removeAll { $0 == hash }
        order.append(hash)
    }

    private func ensureLoaded() {
        lock.lock()
        if loaded { lock.unlock(); return }
        loaded = true
        lock.unlock()
        guard let fileURL, FileManager.default.fileExists(atPath: fileURL.path), let raw = try? Data(contentsOf: fileURL) else { return }
        let decoded = decodeCoverColorDiskEntries(raw, maxEntries: maxEntries)
        lock.lock(); defer { lock.unlock() }
        if entries.isEmpty {
            for (hash, argb) in decoded { entries[hash] = argb; touch(hash) }
            while entries.count > maxEntries, let eldest = order.first { order.removeFirst(); entries.removeValue(forKey: eldest) }
        }
    }

    func get(cacheKey: String) -> UInt32? {
        guard fileURL != nil else { return nil }
        ensureLoaded()
        let hash = hashCoverColorKey64(cacheKey)
        lock.lock(); defer { lock.unlock() }
        guard let argb = entries[hash] else { return nil }
        touch(hash)
        return UInt32(bitPattern: argb)
    }

    func put(cacheKey: String, argb: UInt32) {
        guard fileURL != nil else { return }
        ensureLoaded()
        let hash = hashCoverColorKey64(cacheKey)
        let value = Int32(bitPattern: argb)
        var shouldFlush = false
        lock.lock()
        if entries[hash] != value {
            entries[hash] = value
            touch(hash)
            while entries.count > maxEntries, let eldest = order.first { order.removeFirst(); entries.removeValue(forKey: eldest) }
            pendingWrites += 1
            shouldFlush = pendingWrites >= flushBatchThreshold
        }
        lock.unlock()
        if shouldFlush { flush() }
    }

    func flush() {
        guard let fileURL else { return }
        lock.lock()
        if pendingWrites == 0 { lock.unlock(); return }
        pendingWrites = 0
        let snapshot = order.compactMap { hash -> (Int64, Int32)? in entries[hash].map { (hash, $0) } }
        lock.unlock()
        let data = encodeCoverColorDiskEntries(snapshot)
        try? FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? data.write(to: fileURL, options: .atomic)
    }
}