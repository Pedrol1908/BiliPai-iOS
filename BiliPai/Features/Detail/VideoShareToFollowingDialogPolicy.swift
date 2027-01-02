import Foundation

/// 上游 video/share/VideoShareToFollowingDialog.kt 的 Swift 对照：视频分享给关注的人/私信好友的呈现覆盖与成功回调。
struct VideoShareToFollowingDialogSpec: Equatable {
    var bvid: String
    var title: String
    var cover: String
    var url: String
    var presentation: String
    var deliversOnSuccess: Bool = true
}

func resolveVideoShareToFollowingDialogSpec(_ payload: VideoSharePayloadInput) -> VideoShareToFollowingDialogSpec {
    VideoShareToFollowingDialogSpec(bvid: payload.bvid, title: payload.title, cover: payload.cover, url: payload.url.isEmpty ? "https://www.bilibili.com/video/\(payload.bvid)" : payload.url, presentation: resolveVideoSharePresentation(isLandscape: payload.isLandscape))
}

func shouldInvokeVideoShareSuccessCallback(count: Int) -> Bool { count >= 0 }