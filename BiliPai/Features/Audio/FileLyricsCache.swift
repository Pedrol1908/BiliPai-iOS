import Foundation

/// 上游 FileLyricsCache.kt 的 Swift 对照：歌词文档内存 LRU（16 条）+ 磁盘 JSON 缓存（临时文件原子替换）。
private let MEMORY_LYRICS_CACHE_MAX_ENTRIES = 16

enum FileLyricsCacheNaming {
    private static let portableRegex = try! NSRegularExpression(pattern: "[^A-Za-z0-9._-]")
    private static let legacyRegex = try! NSRegularExpression(pattern: "[^A-Za-z0-9._:-]")

    private static func replace(_ key: String, regex: NSRegularExpression) -> String {
        let ns = key as NSString
        return regex.stringByReplacingMatches(in: key, range: NSRange(location: 0, length: ns.length), withTemplate: "_")
    }

    /// 第一个文件名可跨平台；第二个兼容此前允许冒号的旧缓存。
    static func lyricCacheFileNamesForKey(_ key: String) -> [String] {
        let portableName = replace(key, regex: portableRegex) + ".json"
        let legacyName = replace(key, regex: legacyRegex) + ".json"
        return portableName == legacyName ? [portableName] : [portableName, legacyName]
    }
}

final class FileLyricsCache {
    private let directory: URL
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    private var memoryCache: [String: LyricDocument] = [:]
    private var accessOrder: [String] = []
    private let lock = NSLock()

    init(directory: URL) {
        self.directory = directory
    }

    func read(key: String) -> LyricDocument? {
        lock.lock(); defer { lock.unlock() }
        if let cached = memoryCache[key] {
            touch(key)
            return cached
        }
        for name in FileLyricsCacheNaming.lyricCacheFileNamesForKey(key) {
            let url = directory.appendingPathComponent(name)
            guard FileManager.default.fileExists(atPath: url.path) else { continue }
            guard let data = try? Data(contentsOf: url), let document = try? decoder.decode(LyricDocument.self, from: data) else { continue }
            storeMemory(key, document)
            return document
        }
        return nil
    }

    func write(key: String, document: LyricDocument) throws {
        lock.lock(); defer { lock.unlock() }
        storeMemory(key, document)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let names = FileLyricsCacheNaming.lyricCacheFileNamesForKey(key)
        let destination = directory.appendingPathComponent(names[0])
        let temporary = directory.appendingPathComponent(destination.lastPathComponent + ".tmp")
        try encoder.encode(document).write(to: temporary, options: .atomic)
        if FileManager.default.fileExists(atPath: destination.path) {
            _ = try FileManager.default.replaceItemAt(destination, withItemAt: temporary)
        } else {
            try FileManager.default.moveItem(at: temporary, to: destination)
        }
    }

    private func storeMemory(_ key: String, _ document: LyricDocument) {
        memoryCache[key] = document
        touch(key)
        while accessOrder.count > MEMORY_LYRICS_CACHE_MAX_ENTRIES {
            let oldest = accessOrder.removeFirst()
            memoryCache.removeValue(forKey: oldest)
        }
    }

    private func touch(_ key: String) {
        accessOrder.removeAll { $0 == key }
        accessOrder.append(key)
    }
}