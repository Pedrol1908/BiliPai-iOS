import Foundation

/// 上游 OfflinePlaybackSessionPolicy.kt 的 Swift 对照：离线播放会话注册条件、元数据与迷你播放器负载。
struct OfflineDownloadTask: Equatable {
    var title: String = ""
    var ownerName: String = ""
    var isAudioOnly: Bool = false
    var cover: String = ""
    var bvid: String = ""
    var cid: Int64 = 0
}

struct OfflinePlaybackSessionMetadata: Equatable {
    let title: String
    let artist: String
    let coverUrl: String
}

struct OfflineMiniPlayerPayload: Equatable {
    let bvid: String
    let cid: Int64
    let title: String
    let owner: String
    let coverUrl: String
}

enum OfflinePlaybackSessionPolicy {
    private static func nonBlank(_ value: String) -> Bool {
        !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    static func shouldRegisterOfflinePlaybackSession(fileExists: Bool, filePath: String?) -> Bool {
        fileExists && !(filePath ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    static func resolveOfflinePlaybackSessionMetadata(task: OfflineDownloadTask) -> OfflinePlaybackSessionMetadata {
        let title = nonBlank(task.title) ? task.title : "离线视频"
        let artist = nonBlank(task.ownerName) ? task.ownerName : (task.isAudioOnly ? "离线音频" : "离线视频")
        return OfflinePlaybackSessionMetadata(title: title, artist: artist, coverUrl: task.cover)
    }

    static func resolveOfflineMiniPlayerPayload(task: OfflineDownloadTask) -> OfflineMiniPlayerPayload {
        let metadata = resolveOfflinePlaybackSessionMetadata(task: task)
        return OfflineMiniPlayerPayload(bvid: task.bvid, cid: task.cid, title: metadata.title, owner: metadata.artist, coverUrl: metadata.coverUrl)
    }
}