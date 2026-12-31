import Foundation

/// 上游 VideoPlayerMetadata.kt 的 Swift 对照：播放器只订阅媒体身份与展示信息。
struct VideoPlayerMetadata: Equatable {
    let bvid: String
    let cid: Int64
    let title: String
    let artist: String
    let coverUrl: String
}

enum VideoPlayerMetadataMapper {
    static func playerMetadata(bvid: String, cid: Int64, title: String, artist: String, coverUrl: String) -> VideoPlayerMetadata {
        VideoPlayerMetadata(bvid: bvid, cid: cid, title: title, artist: artist, coverUrl: coverUrl)
    }
}