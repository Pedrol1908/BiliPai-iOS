import Foundation

/// 上游 BackgroundAudioProtocol.kt 的 Swift 对照：后台音频快照模型、持久化清理、可转移判定、分P展开与下一曲索引。
let AUDIO_PREPARE = "bilipai.audio.PREPARE"
let AUDIO_COMMIT = "bilipai.audio.COMMIT"
let AUDIO_RETURN = "bilipai.audio.RETURN"
let AUDIO_SNAPSHOT = "bilipai.audio.SNAPSHOT"
let AUDIO_TRANSPORT = "bilipai.audio.TRANSPORT"
let AUDIO_SLEEP_TIMER = "bilipai.audio.SLEEP_TIMER"
let AUDIO_CLOSE = "bilipai.audio.CLOSE"
let AUDIO_PAYLOAD = "payload"

enum PlaybackSleepTimer: Codable, Equatable {
    case countdown(minutes: Int, deadlineMs: Int64)
    case afterCurrent(bvid: String, cid: Int64)
}

struct BackgroundAudioPlaylistItem: Codable, Equatable {
    var bvid: String = ""
    var cid: Int64 = 0
    var title: String = ""
    var cover: String = ""
    var owner: String = ""
    var ownerFace: String = ""
    var duration: Int64 = 0
    var isLocalAudio: Bool = false
    var localAudioUri: String? = nil
    var isBangumi: Bool = false
}

struct BackgroundAudioSnapshot: Codable, Equatable {
    var queue: [BackgroundAudioPlaylistItem]
    var index: Int
    var positionMs: Int64
    var playing: Bool
    var speed: Float
    var accountMid: Int64?
    var playMode: String = "SEQUENTIAL"
    var shuffle: Bool = false
    var quality: Int = 64
    var audioQuality: Int = -1
    var audioUrl: String = ""
    var audioLanguage: String? = nil
    var volume: Float = 1
    var handleAudioFocus: Bool = true
    var reportHistory: Bool = false
    var savedPlayMode: String? = nil
    var savedShuffle: Bool? = nil
    var backgroundPlaybackOverride: Bool? = nil
    var backgroundOverrideBvid: String? = nil
    var sleepTimer: PlaybackSleepTimer? = nil
    var sleepTimerFadeEnabled: Bool = true
    var sleepTimerFadeDurationSec: Int = SLEEP_TIMER_FADE_DURATION_DEFAULT_SEC
    var preferredAudioQuality: Int? = nil
    var preparedAudioQualityPreference: Int? = nil
    var manualAudioQualityOutputDeviceId: Int? = nil
    var current: BackgroundAudioPlaylistItem? { queue.indices.contains(index) ? queue[index] : nil }
    var baseAudioQuality: Int { preferredAudioQuality ?? audioQuality }
}

struct BackgroundAudioViewPage: Equatable {
    var cid: Int64 = 0
    var part: String = ""
    var duration: Int64 = 0
}

struct BackgroundAudioViewInfo: Equatable {
    var bvid: String = ""
    var title: String = ""
    var pic: String = ""
    var ownerName: String = ""
    var ownerFace: String = ""
    var pages: [BackgroundAudioViewPage] = []
}

enum BackgroundAudioProtocolPolicy {
    static func forPersistence(_ snapshot: BackgroundAudioSnapshot) -> BackgroundAudioSnapshot {
        var updated = snapshot
        if let saved = snapshot.savedPlayMode { updated.playMode = saved }
        if let saved = snapshot.savedShuffle { updated.shuffle = saved }
        updated.backgroundPlaybackOverride = nil
        updated.backgroundOverrideBvid = nil
        updated.sleepTimer = nil
        updated.preparedAudioQualityPreference = nil
        updated.manualAudioQualityOutputDeviceId = nil
        return updated
    }

    private static func isLocalAudioUri(_ uri: String?) -> Bool {
        guard let uri = uri, let scheme = URL(string: uri)?.scheme?.lowercased() else { return false }
        return scheme == "file" || scheme == "content" || scheme == "local-audio"
    }

    static func canTransferBackgroundAudio(listening: Bool, hasPageOwner: Bool, liveOrPip: Bool, hasSeparatePlaybackAccount: Bool, snapshot: BackgroundAudioSnapshot) -> Bool {
        guard let current = snapshot.current else { return false }
        let validAudioUrl: Bool
        if current.isLocalAudio { validAudioUrl = isLocalAudioUri(snapshot.audioUrl) || isLocalAudioUri(current.localAudioUri) }
        else { validAudioUrl = snapshot.audioUrl.hasPrefix("https://") }
        let uniqueKeys = Set(snapshot.queue.map { $0.bvid + "#" + String($0.cid) })
        return listening && !hasPageOwner && !liveOrPip && !hasSeparatePlaybackAccount && !snapshot.queue.isEmpty && snapshot.queue.count <= 128 && !snapshot.queue.contains(where: { $0.isBangumi || $0.bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }) && uniqueKeys.count == snapshot.queue.count && validAudioUrl && snapshot.speed.isFinite && snapshot.speed >= 0.25 && snapshot.speed <= 4
    }

    static func expandCurrentVideoPagesForBackgroundTransfer(queue: [BackgroundAudioPlaylistItem], index: Int, info: BackgroundAudioViewInfo?, currentBvid: String?, currentCid: Int64) -> ([BackgroundAudioPlaylistItem], Int) {
        if index < 0 || index >= queue.count { return (queue, index) }
        var updated = queue
        updated[index].cid = currentCid
        guard let info = info, let currentBvid = currentBvid, !currentBvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, info.bvid == currentBvid, info.pages.count > 1 else { return (updated, index) }
        if updated.filter({ $0.bvid == currentBvid }).count != 1 { return (updated, index) }
        if updated.count + info.pages.count - 1 > 128 { return (updated, index) }
        let baseItem = updated[index]
        let pageItems = info.pages.enumerated().map { pageIdx, page -> BackgroundAudioPlaylistItem in
            let title = page.part.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? (pageIdx == 0 ? info.title : "P" + String(pageIdx + 1)) : page.part
            return BackgroundAudioPlaylistItem(bvid: currentBvid, cid: page.cid, title: title, cover: baseItem.cover.isEmpty ? info.pic : baseItem.cover, owner: baseItem.owner.isEmpty ? info.ownerName : baseItem.owner, ownerFace: baseItem.ownerFace.isEmpty ? info.ownerFace : baseItem.ownerFace, duration: page.duration)
        }
        updated.remove(at: index)
        updated.insert(contentsOf: pageItems, at: index)
        let pageOffset = max(info.pages.firstIndex(where: { $0.cid == currentCid }) ?? 0, 0)
        return (updated, index + pageOffset)
    }

    static func nextBackgroundAudioIndex(size: Int, index: Int, mode: String, shuffle: Bool) -> Int? {
        if index < 0 || index >= size { return nil }
        let normalized = mode.uppercased()
        if normalized == "REPEAT_ONE" || (size == 1 && normalized == "REPEAT_ALL") { return index }
        if shuffle || normalized == "SHUFFLE" {
            if size <= 1 { return index }
            let offset = Int.random(in: 1..<size)
            return (index + offset) % size
        }
        if index + 1 < size { return index + 1 }
        if normalized == "REPEAT_ALL" { return 0 }
        return nil
    }
}