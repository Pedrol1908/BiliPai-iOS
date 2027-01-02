import Foundation

/// 上游 video/share/VideoShareAnchor.kt 的 Swift 对照：同一详情页多个分享按钮各自测量，点击时记录真实来源供玻璃菜单锚定。
final class VideoShareAnchorState {
    var source: String? = nil
    init(source: String? = nil) { self.source = source }
}

struct VideoShareAnchorResolution: Equatable {
    var useGlassMenuSource: Bool
    var recordedSource: String?
}

func resolveVideoShareAnchor(state: VideoShareAnchorState?, glassMenuAvailable: Bool, source: String, enabled: Bool) -> VideoShareAnchorResolution {
    if state == nil || !glassMenuAvailable || !enabled { return VideoShareAnchorResolution(useGlassMenuSource: false, recordedSource: nil) }
    return VideoShareAnchorResolution(useGlassMenuSource: true, recordedSource: source)
}

func activateVideoShareAnchor(_ state: VideoShareAnchorState?, source: String, shouldInvokeClick: Bool = true) -> Bool {
    guard let state = state, shouldInvokeClick else { return false }
    state.source = source
    return true
}

func shouldCaptureVideoShareSurface(enabled: Bool) -> Bool { enabled }