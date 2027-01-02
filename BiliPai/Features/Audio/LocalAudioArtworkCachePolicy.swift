import Foundation

/// 上游 audio/local/LocalAudioArtworkCache.kt 的 Swift 对照：本地音频封面按需提取（600px 上限、JPEG 86 质量、48MB 磁盘 LRU、并发 2 与无封面负缓存）。
let LOCAL_AUDIO_COVER_CACHE_DIR = "local_audio_covers"
let LOCAL_AUDIO_COVER_MAX_DIMENSION_PX = 600
let LOCAL_AUDIO_COVER_JPEG_QUALITY = 86
let LOCAL_AUDIO_COVER_CACHE_MAX_BYTES: Int64 = 48 * 1024 * 1024
let LOCAL_AUDIO_COVER_MAX_CONCURRENCY = 2

func resolveLocalAudioCoverMaxDimension(widthPx: Int, heightPx: Int) -> (width: Int, height: Int) {
    let w = max(widthPx, 0)
    let h = max(heightPx, 0)
    let longest = max(w, h)
    if longest <= LOCAL_AUDIO_COVER_MAX_DIMENSION_PX || longest == 0 { return (w, h) }
    let scale = Float(LOCAL_AUDIO_COVER_MAX_DIMENSION_PX) / Float(longest)
    return (max(Int((Float(w) * scale).rounded()), 1), max(Int((Float(h) * scale).rounded()), 1))
}

func shouldMarkLocalAudioCoverAsNegative(hasEmbeddedArtwork: Bool, extractionFailed: Bool) -> Bool { !hasEmbeddedArtwork || extractionFailed }
func shouldEvictLocalAudioCoverCache(totalBytes: Int64) -> Bool { totalBytes > LOCAL_AUDIO_COVER_CACHE_MAX_BYTES }
func shouldPropagateLocalAudioCoverCancellation() -> Bool { true }