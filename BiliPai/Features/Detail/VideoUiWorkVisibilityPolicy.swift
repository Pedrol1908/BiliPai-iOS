import Foundation

/// 上游 video/screen/VideoUiWorkVisibility.kt 的 Swift 对照：UI 工作消费者只传播当前内容身份与需求回调；面板在自身窗口判断焦点。
struct VideoUiWorkVisibilityMedia: Equatable {
    var bvid: String
    var cid: Int64
}

struct VideoUiWorkConsumerKey: Equatable {
    var kind: String
    var media: VideoUiWorkVisibilityMedia
}

func resolveVideoUiWorkMedia(bvid: String, cid: Int64, isSuccess: Bool) -> VideoUiWorkVisibilityMedia? {
    if !isSuccess { return nil }
    let normalized = bvid.trimmingCharacters(in: .whitespacesAndNewlines)
    if normalized.isEmpty || cid <= 0 { return nil }
    return VideoUiWorkVisibilityMedia(bvid: normalized, cid: cid)
}

func resolveVideoUiWorkConsumer(owner: String, kind: String, media: VideoUiWorkVisibilityMedia?, active: Bool) -> (owner: String, consumer: VideoUiWorkConsumerKey?)? {
    let key: VideoUiWorkConsumerKey? = active ? media.map { VideoUiWorkConsumerKey(kind: kind, media: $0) } : nil
    return (owner, key)
}

func shouldActivateVideoUiWorkConsumer(active: Bool) -> Bool { active }