import Foundation

/// 上游 download/DownloadTrackMuxer.kt 的 Swift 对照：下载音视频轨道合并（非 AAC 音频或 Dolby Vision 视频保留分离轨道；MIME 归一；合并失败清理与取消透传）。
func normalizeDownloadTrackMime(_ mime: String?) -> String? {
    let trimmed = mime?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() ?? ""
    return trimmed.isEmpty ? nil : trimmed
}

func shouldKeepSplitDownloadTracks(videoMime: String?, audioMime: String?) -> Bool {
    let audio = normalizeDownloadTrackMime(audioMime)
    let nonStandardMp4Audio = audio != nil && audio != "audio/mp4a-latm"
    let isDolbyVision = normalizeDownloadTrackMime(videoMime) == "video/dolby-vision"
    return nonStandardMp4Audio || isDolbyVision
}

struct DownloadTrackMergeSpec: Equatable {
    var videoPath: String?
    var audioPath: String?
    var outputPath: String
    var keepsSplitTracks: Bool
    var canMerge: Bool
    var preservesMetadata: Bool = true
}

func resolveDownloadTrackMergeSpec(videoPath: String?, audioPath: String?, outputPath: String, videoMime: String?, audioMime: String?) -> DownloadTrackMergeSpec {
    let keepSplit = shouldKeepSplitDownloadTracks(videoMime: videoMime, audioMime: audioMime)
    let hasVideo = !(videoPath?.isEmpty ?? true)
    let hasAudio = !(audioPath?.isEmpty ?? true)
    return DownloadTrackMergeSpec(videoPath: videoPath, audioPath: audioPath, outputPath: outputPath, keepsSplitTracks: keepSplit, canMerge: !keepSplit && (hasVideo || hasAudio) && !outputPath.isEmpty)
}

func shouldDeletePartialMergedFileOnFailure() -> Bool { true }
func shouldPropagateDownloadMergeCancellation() -> Bool { true }