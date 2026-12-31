import Foundation

/// 上游 AudioLibraryPolicy.kt 的 Swift 对照：音频库 mediaId 定位、请求索引回退与快照选择。
struct AudioLibraryPlaylistItem: Equatable {
    var bvid: String = ""
    var cid: Int64 = 0
}

enum AudioLibrarySleepTimer: Equatable {
    case off, afterCurrent
}

struct AudioLibrarySnapshot: Equatable {
    var queue: [AudioLibraryPlaylistItem]
    var index: Int
    var audioUrl: String
    var playing: Bool
    var positionMs: Int64
    var accountMid: Int64?
    var sleepTimer: AudioLibrarySleepTimer?
    var playMode: String = "SEQUENTIAL"
    var current: AudioLibraryPlaylistItem? {
        queue.indices.contains(index) ? queue[index] : nil
    }
}

enum AudioLibraryPolicy {
    static func findAudioLibraryEntryIndex(parent: String, queue: [AudioLibraryPlaylistItem], mediaId: String) -> Int {
        if let exact = queue.firstIndex(where: { parent + "/" + $0.bvid + ":" + String($0.cid) == mediaId }) { return exact }
        let suffix: String
        if let slash = mediaId.firstIndex(of: "/") { suffix = String(mediaId[mediaId.index(after: slash)...]) } else { suffix = "" }
        let bvid: String
        let cidPart: String
        if let colon = suffix.firstIndex(of: ":") {
            bvid = String(suffix[..<colon])
            cidPart = String(suffix[suffix.index(after: colon)...])
        } else {
            bvid = suffix
            cidPart = ""
        }
        if bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return -1 }
        let requestedCid = Int64(cidPart) ?? 0
        return queue.firstIndex(where: { entry in
            entry.bvid == bvid && (requestedCid <= 0 || entry.cid <= 0 || entry.cid == requestedCid)
        }) ?? -1
    }

    static func resolveRequestedLibraryMediaId(mediaIds: [String], startIndex: Int) -> String {
        precondition(!mediaIds.isEmpty, "Media item list is empty")
        let safeIndex = mediaIds.indices.contains(startIndex) ? startIndex : 0
        return mediaIds[safeIndex]
    }

    static func selectAudioLibraryRequest(saved: AudioLibrarySnapshot?, queue: [AudioLibraryPlaylistItem], index: Int, accountMid: Int64?) -> AudioLibrarySnapshot {
        precondition(queue.indices.contains(index), "Queue index out of range")
        precondition(saved == nil || saved?.accountMid == accountMid, "Account changed")
        let selected = queue[index]
        let samePart = saved?.current?.bvid == selected.bvid && saved?.current?.cid == selected.cid
        if var existing = saved {
            existing.queue = queue
            existing.index = index
            existing.audioUrl = ""
            existing.playing = false
            existing.positionMs = samePart ? existing.positionMs : 0
            if existing.sleepTimer == .afterCurrent && !samePart { existing.sleepTimer = nil }
            return existing
        }
        return AudioLibrarySnapshot(queue: queue, index: index, audioUrl: "", playing: false, positionMs: 0, accountMid: accountMid, sleepTimer: nil)
    }
}