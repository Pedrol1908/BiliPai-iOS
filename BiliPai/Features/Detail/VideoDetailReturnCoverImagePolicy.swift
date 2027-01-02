import Foundation

/// 上游 video/screen/VideoDetailReturnCoverImage.kt 的 Swift 对照：详情返回封面图（圆角裁切、返回时使用封面占位、抑制全局占位与降级）。
struct VideoDetailReturnCoverImageSpec: Equatable {
    var coverUrl: String?
    var cornerRadiusDp: Float
    var clipsToRoundedRect: Bool = true
    var suppressesGlobalPlaceholder: Bool = true
    var crossfades: Bool = true
    var usesDecodePolicy: Bool = true
}

func resolveVideoDetailReturnCoverImageSpec(coverUrl: String?, cornerRadiusDp: Float, isReturning: Bool) -> VideoDetailReturnCoverImageSpec {
    let url = coverUrl?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return VideoDetailReturnCoverImageSpec(coverUrl: url.isEmpty ? nil : url, cornerRadiusDp: max(cornerRadiusDp, 0), suppressesGlobalPlaceholder: true, crossfades: !isReturning)
}

func shouldShowVideoDetailReturnCover(isReturning: Bool, hasCoverUrl: Bool) -> Bool { isReturning && hasCoverUrl }