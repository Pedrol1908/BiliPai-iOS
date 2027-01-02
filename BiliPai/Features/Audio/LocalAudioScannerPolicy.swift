import Foundation

/// 上游 audio/local/LocalAudioScanner.kt 的 Swift 对照：本地音频扫描（SAF 最大深度 12、元数据并发 3、Android 13 起 READ_MEDIA_AUDIO 权限与扫描进度）。
let LOCAL_AUDIO_SCANNER_MAX_SAF_DEPTH = 12
let LOCAL_AUDIO_SCANNER_SAF_METADATA_CONCURRENCY = 3

struct LocalAudioScanProgressSpec: Equatable {
    var scannedFiles: Int
    var matchedTracks: Int
    var currentFolder: String
}

func resolveLocalAudioReadPermission(sdkInt: Int) -> String {
    sdkInt >= 33 ? "READ_MEDIA_AUDIO" : "READ_EXTERNAL_STORAGE"
}

func resolveLocalAudioScanProgressSpec(scannedFiles: Int, matchedTracks: Int, currentFolder: String) -> LocalAudioScanProgressSpec {
    LocalAudioScanProgressSpec(scannedFiles: max(scannedFiles, 0), matchedTracks: max(matchedTracks, 0), currentFolder: currentFolder)
}

func shouldContinueLocalAudioSafTraversal(depth: Int) -> Bool { depth < LOCAL_AUDIO_SCANNER_MAX_SAF_DEPTH }