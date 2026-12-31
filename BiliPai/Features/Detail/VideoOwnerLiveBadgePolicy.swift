import Foundation

/// 上游 video/ui/section/VideoOwnerLiveBadge.kt 的 Swift 对照：UP 开播徽章显示条件、房间号从字段或直播 URL 解析与点击门控。
func shouldShowVideoOwnerLiveBadge(liveStatus: Int?) -> Bool {
    liveStatus == 1
}

func resolveVideoOwnerLiveRoomId(roomId: Int64?, url: String?) -> Int64? {
    if let roomId, roomId > 0 { return roomId }
    guard let url, !url.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
    if let components = URLComponents(string: url), let host = components.host, host.contains("live.bilibili.com") {
        let pathParts = components.path.split(separator: "/")
        if let first = pathParts.first, let id = Int64(first), id > 0 { return id }
    }
    if let range = url.range(of: "live.bilibili.com/") {
        let rest = url[range.upperBound...]
        let digits = rest.prefix { $0.isNumber }
        if let id = Int64(digits), id > 0 { return id }
    }
    return nil
}

func shouldEnableVideoOwnerLiveBadgeClick(roomId: Int64?, hasOpenCallback: Bool) -> Bool {
    roomId != nil && hasOpenCallback
}

func videoOwnerLiveRoomUrl(roomId: Int64) -> String {
    "https://live.bilibili.com/\(roomId)"
}