import Foundation

/// 上游 HomeUpAvatarCacheStore.kt 的 Swift 对照：首页 UP 主头像 URL 文件缓存（最多 320 条/7 天 TTL）。
struct HomeUpAvatarCacheEntry: Codable, Equatable {
    var mid: Int64
    var face: String
    var updatedAtMs: Int64
}

struct HomeUpAvatarCacheSnapshot: Codable {
    var entries: [HomeUpAvatarCacheEntry] = []
}

struct HomeUpAvatarVideoOwner: Equatable {
    var mid: Int64 = 0
    var face: String = ""
}

struct HomeUpAvatarVideo: Equatable {
    var owner: HomeUpAvatarVideoOwner = HomeUpAvatarVideoOwner()
}

enum HomeUpAvatarCacheStore {
    static let maxEntries = 320
    static let maxAgeMs: Int64 = 7 * 24 * 60 * 60 * 1000
    private static var loadedFilePath: String? = nil
    private static var entries: [Int64: HomeUpAvatarCacheEntry] = [:]

    private static func ensureLoadedLocked(fileURL: URL, nowMs: Int64) {
        let path = fileURL.path
        if loadedFilePath == path { return }
        loadedFilePath = path
        entries = [:]
        guard let data = try? Data(contentsOf: fileURL), let snapshot = try? JSONDecoder().decode(HomeUpAvatarCacheSnapshot.self, from: data) else { return }
        for entry in snapshot.entries where entry.mid > 0 && !entry.face.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && (nowMs - entry.updatedAtMs) >= 0 && (nowMs - entry.updatedAtMs) <= maxAgeMs {
            entries[entry.mid] = entry
        }
        trimToLimitLocked()
    }

    private static func trimToLimitLocked(maxEntries: Int = HomeUpAvatarCacheStore.maxEntries) {
        while entries.count > maxEntries {
            guard let eldest = entries.min(by: { $0.value.updatedAtMs < $1.value.updatedAtMs })?.key else { break }
            entries.removeValue(forKey: eldest)
        }
    }

    private static func writeSnapshotLocked(fileURL: URL) {
        let snapshot = HomeUpAvatarCacheSnapshot(entries: Array(entries.values))
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        try? FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? data.write(to: fileURL, options: .atomic)
    }

    static func readFaces(fileURL: URL, mids: [Int64], nowMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000)) -> [Int64: String] {
        if mids.isEmpty { return [:] }
        ensureLoadedLocked(fileURL: fileURL, nowMs: nowMs)
        for (mid, entry) in entries where (nowMs - entry.updatedAtMs) < 0 || (nowMs - entry.updatedAtMs) > maxAgeMs { entries.removeValue(forKey: mid) }
        var result: [Int64: String] = [:]
        for mid in mids where mid > 0 {
            if let entry = entries[mid], !entry.face.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { result[mid] = entry.face }
        }
        return result
    }

    static func putFaces(fileURL: URL, faces: [Int64: String], nowMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000), maxEntries: Int = HomeUpAvatarCacheStore.maxEntries) {
        if faces.isEmpty { return }
        ensureLoadedLocked(fileURL: fileURL, nowMs: nowMs)
        var changed = false
        for (mid, face) in faces {
            if mid <= 0 || face.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { continue }
            if entries[mid]?.face != face { changed = true }
            entries[mid] = HomeUpAvatarCacheEntry(mid: mid, face: face, updatedAtMs: nowMs)
        }
        if !changed { return }
        trimToLimitLocked(maxEntries: maxEntries)
        writeSnapshotLocked(fileURL: fileURL)
    }

    static func rememberFacesFromVideos(fileURL: URL, videos: [HomeUpAvatarVideo], nowMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000)) {
        if videos.isEmpty { return }
        var faces: [Int64: String] = [:]
        for video in videos {
            let mid = video.owner.mid
            let face = video.owner.face
            if mid > 0 && !face.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && faces[mid] == nil { faces[mid] = face }
        }
        if !faces.isEmpty { putFaces(fileURL: fileURL, faces: faces, nowMs: nowMs) }
    }

    static func trimMemoryForBackground() {
        loadedFilePath = nil
        entries = [:]
    }
}