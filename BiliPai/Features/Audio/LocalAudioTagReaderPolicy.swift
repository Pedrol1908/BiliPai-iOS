import Foundation

/// 上游 audio/local/LocalAudioTagReader.kt 的 Swift 对照：本地音频歌词读取（LRC 上限 512KiB、标签头 4MiB、ATOM 扫描 256 步；优先已记录 LRC URI → 同名 .lrc → 内嵌歌词）。
let LOCAL_AUDIO_MAX_LRC_BYTES = 512 * 1024
let LOCAL_AUDIO_MAX_TAG_HEADER_BYTES = 4 * 1024 * 1024
let LOCAL_AUDIO_MAX_ATOM_SCAN_STEPS = 256

func resolveLocalAudioLyricsSource(hasLyricsUri: Bool, hasSiblingLrc: Bool, hasEmbeddedLyrics: Bool) -> String? {
    if hasLyricsUri { return "LRC_URI" }
    if hasSiblingLrc { return "SIBLING_LRC" }
    if hasEmbeddedLyrics { return "EMBEDDED" }
    return nil
}

func isLocalLrcSizeAcceptable(_ byteCount: Int64) -> Bool { byteCount >= 0 && byteCount <= Int64(LOCAL_AUDIO_MAX_LRC_BYTES) }

func isLocalTagHeaderSizeAcceptable(_ byteCount: Int64) -> Bool { byteCount >= 0 && byteCount <= Int64(LOCAL_AUDIO_MAX_TAG_HEADER_BYTES) }

func shouldStopLocalAudioAtomScan(step: Int) -> Bool { step >= LOCAL_AUDIO_MAX_ATOM_SCAN_STEPS }

func extractLocalAudioBaseFileName(_ fileName: String) -> String {
    let name = fileName as NSString
    return name.deletingPathExtension
}