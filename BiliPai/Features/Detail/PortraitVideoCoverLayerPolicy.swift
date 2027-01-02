import Foundation

/// 上游 video/ui/pager/PortraitVideoCoverLayer.kt 的 Swift 对照：竖屏视频封面层（首帧前显示封面、裁切填充、淡出、加载门控与暗色滤镜）。
struct PortraitVideoCoverLayerSpec: Equatable {
    var visible: Bool
    var coverUrl: String?
    var usesCropScale: Bool = true
    var clipsToBounds: Bool = true
    var fadesOutOnFirstFrame: Bool = true
    var dimFilterEnabled: Bool
    var allowsPageImageLoading: Bool
}

func resolvePortraitVideoCoverLayerSpec(coverUrl: String?, firstFrameRendered: Bool, dimFilterEnabled: Bool, allowsPageImageLoading: Bool) -> PortraitVideoCoverLayerSpec {
    let url = coverUrl?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let hasCover = !url.isEmpty
    return PortraitVideoCoverLayerSpec(visible: hasCover && !firstFrameRendered, coverUrl: hasCover ? url : nil, dimFilterEnabled: dimFilterEnabled, allowsPageImageLoading: allowsPageImageLoading)
}

func shouldShowPortraitCoverPlaceholder(hasCover: Bool, videoReady: Bool) -> Bool { hasCover && !videoReady }