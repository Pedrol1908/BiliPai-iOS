import Foundation

/// 上游 live/LiveRoomCard.kt 的 Swift 对照：直播房间卡（封面比例、标题两行省略、UP 名与分区、人气与开播徽标、系统手势排除与点击长按）。
struct LiveRoomCardSpec: Equatable {
    var roomId: Int64
    var title: String
    var upName: String
    var coverUrl: String?
    var aspectRatio: Float = 16.0 / 9.0
    var titleMaxLines: Int = 2
    var isLive: Bool
    var watchingText: String?
    var usesSystemGestureExclusion: Bool = true
}

func resolveLiveRoomCardSpec(roomId: Int64, title: String, upName: String, coverUrl: String?, watchingCount: Int, isLive: Bool) -> LiveRoomCardSpec {
    let url = coverUrl?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let watching: String? = watchingCount > 0 ? (watchingCount >= 10000 ? String(format: "%.1f万", Double(watchingCount) / 10000) : "\(watchingCount)") : nil
    return LiveRoomCardSpec(roomId: roomId, title: title, upName: upName, coverUrl: url.isEmpty ? nil : url, isLive: isLive, watchingText: watching)
}

func shouldOpenLiveRoomCard(roomId: Int64, isLive: Bool) -> Bool { isLive && roomId > 0 }