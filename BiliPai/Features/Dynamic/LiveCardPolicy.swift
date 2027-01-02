import Foundation

/// 上游 dynamic/components/LiveCard.kt 的 Swift 对照：动态直播卡（房间标题/UP 名/封面/分区/人气与开播徽标，点击进入直播间）。
struct LiveCardSpec: Equatable {
    var roomId: Int64
    var title: String
    var upName: String
    var coverUrl: String?
    var areaName: String?
    var watchingCountText: String?
    var isLive: Bool
}

func resolveLiveCardSpec(roomId: Int64, title: String, upName: String, coverUrl: String?, areaName: String?, watchingCount: Int, isLive: Bool) -> LiveCardSpec {
    let cover = coverUrl?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let countText: String? = watchingCount > 0 ? (watchingCount >= 10000 ? String(format: "%.1f万", Double(watchingCount) / 10000) : "\(watchingCount)") : nil
    return LiveCardSpec(roomId: roomId, title: title, upName: upName, coverUrl: cover.isEmpty ? nil : cover, areaName: areaName?.isEmpty == false ? areaName : nil, watchingCountText: countText, isLive: isLive)
}

func shouldOpenLiveCardRoom(roomId: Int64, isLive: Bool) -> Bool { isLive && roomId > 0 }