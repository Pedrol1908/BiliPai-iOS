import Foundation

/// 上游 video/share/VideoShareToDynamicDialog.kt 的 Swift 对照：视频分享到动态时的内容分享载荷映射、呈现覆盖与反馈事件。
struct VideoSharePayloadInput: Equatable {
    var bvid: String = ""
    var title: String = ""
    var cover: String = ""
    var url: String = ""
    var isLandscape: Bool = true
}

struct VideoShareToDynamicDialogSpec: Equatable {
    var bvid: String
    var title: String
    var cover: String
    var url: String
    var presentation: String
    var feedbackEvent: String
    var dismissesOnSuccess: Bool = true
}

func resolveVideoSharePresentation(isLandscape: Bool) -> String {
    isLandscape ? "landscape" : "portrait"
}

func resolveVideoShareToDynamicDialogSpec(_ payload: VideoSharePayloadInput) -> VideoShareToDynamicDialogSpec {
    VideoShareToDynamicDialogSpec(bvid: payload.bvid, title: payload.title, cover: payload.cover, url: payload.url.isEmpty ? "https://www.bilibili.com/video/\(payload.bvid)" : payload.url, presentation: resolveVideoSharePresentation(isLandscape: payload.isLandscape), feedbackEvent: "prepared:\(payload.bvid)")
}