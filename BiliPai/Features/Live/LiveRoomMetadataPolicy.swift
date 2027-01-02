import Foundation

/// 上游 LiveRoomMetadataPolicy.kt 的 Swift 对照：合并实时标题/观看数/高能榜与首帧方向，避免旧快照覆盖。
struct LiveRoomMetadataInfo: Equatable {
    var title: String = ""
    var watchedText: String = ""
    var onlineRankText: String = ""
    var isPortrait: Bool = false
    var isVideoOrientationConfirmed: Bool = false
}

enum LiveRoomMetadataPolicy {
    static func mergeLiveRoomMetadata(current: LiveRoomMetadataInfo, published: LiveRoomMetadataInfo, loaded: LiveRoomMetadataInfo) -> LiveRoomMetadataInfo {
        var result = loaded
        result.title = current.title != published.title ? current.title : loaded.title
        result.watchedText = current.watchedText != published.watchedText ? current.watchedText : loaded.watchedText
        result.onlineRankText = current.onlineRankText
        result.isPortrait = current.isVideoOrientationConfirmed ? current.isPortrait : loaded.isPortrait
        result.isVideoOrientationConfirmed = current.isVideoOrientationConfirmed
        return result
    }
}