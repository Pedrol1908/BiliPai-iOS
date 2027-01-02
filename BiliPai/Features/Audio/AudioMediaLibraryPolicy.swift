import Foundation

/// 上游 audio/player/AudioMediaLibrary.kt 的 Swift 对照：系统媒体目录只暴露内容身份（播放地址由音频服务按当前账号重取；隐私保护或账号不匹配返回空；目录 ID 校验）。
let AUDIO_LIBRARY_SNAPSHOT_KEY = "library_snapshot"
let AUDIO_LIBRARY_SNAPSHOT_FALLBACK_KEY = "snapshot"

func shouldExposeAudioMediaLibrarySnapshot(libraryProtected: Bool, snapshotAccountMid: Int64?, currentAccountMid: Int64?) -> Bool {
    if libraryProtected { return false }
    guard let snapshotAccountMid = snapshotAccountMid, let currentAccountMid = currentAccountMid else { return false }
    return snapshotAccountMid == currentAccountMid
}

func isValidAudioMediaLibraryFolderId(_ id: String) -> Bool {
    if ["ROOT", "QUEUE", "LATER", "LOCAL"].contains(id) { return true }
    if id.hasPrefix("LATER:") {
        let suffix = id.replacingOccurrences(of: "LATER:", with: "")
        return (Int(suffix) ?? 0) > 0
    }
    return false
}

func resolveAudioMediaLibrarySnapshotKey(hasPrimary: Bool) -> String {
    hasPrimary ? AUDIO_LIBRARY_SNAPSHOT_KEY : AUDIO_LIBRARY_SNAPSHOT_FALLBACK_KEY
}

func shouldResolvePlaybackUrlAtServiceTime() -> Bool { true }