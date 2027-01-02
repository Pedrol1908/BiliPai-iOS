import Foundation

/// 上游 video/clip/VideoClipTransformerEngine.kt 的 Swift 对照：视频片段导出引擎（起止区间校验、进度、取消、保存相册与 FileProvider、通知与失败原因）。
struct VideoClipRangeSpec: Equatable {
    var startMs: Int64
    var endMs: Int64
    var durationMs: Int64 { max(endMs - startMs, 0) }
}

struct VideoClipTransformerEngineSpec: Equatable {
    var range: VideoClipRangeSpec
    var videoDurationMs: Int64
    var canExport: Bool
    var progress: Float
    var isExporting: Bool
    var errorMessage: String?
    var savesToGallery: Bool = true
}

func resolveVideoClipTransformerEngineSpec(range: VideoClipRangeSpec, videoDurationMs: Int64, progress: Float, isExporting: Bool, errorMessage: String?) -> VideoClipTransformerEngineSpec {
    let duration = max(videoDurationMs, 0)
    let start = min(max(range.startMs, 0), duration)
    let end = min(max(range.endMs, start), duration)
    let trimmed = errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let valid = end > start && end - start >= 1000
    return VideoClipTransformerEngineSpec(range: VideoClipRangeSpec(startMs: start, endMs: end), videoDurationMs: duration, canExport: valid && !isExporting && trimmed.isEmpty, progress: min(max(progress, 0), 1), isExporting: isExporting, errorMessage: trimmed.isEmpty ? nil : trimmed)
}

func shouldCancelVideoClipExport(leaving: Bool) -> Bool { leaving }