import Foundation

/// 上游 VideoUiWorkPolicy.kt 的 Swift 对照：视频 UI 工作可见性许可判定。
enum VideoUiWorkKind: Equatable { case detail, aiSummary, seekPreview }
struct VideoUiWorkMedia: Equatable { let bvid: String; let cid: Int64 }
struct VideoUiWorkConsumer: Equatable { let kind: VideoUiWorkKind; let media: VideoUiWorkMedia }
enum VideoUiWorkPermission: Equatable { case visible, hidden, stale }

enum VideoUiWorkPolicy {
    static func resolveVideoUiWorkPermission(media: VideoUiWorkMedia, requestToken: Int64, currentMedia: VideoUiWorkMedia, currentRequestToken: Int64, consumers: [VideoUiWorkConsumer], inBackground: Bool, kind: VideoUiWorkKind? = nil) -> VideoUiWorkPermission {
        if media.bvid != currentMedia.bvid || requestToken != currentRequestToken { return .stale }
        if let kind, media.cid != currentMedia.cid { return .stale }
        if inBackground { return .hidden }
        let hasConsumer = consumers.contains { consumer in
            consumer.media == currentMedia && (kind == nil || consumer.kind == kind)
        }
        return hasConsumer ? .visible : .hidden
    }
}