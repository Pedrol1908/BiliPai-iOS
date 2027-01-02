import Foundation

/// 上游 livesite/huya/HuyaLiveSite.kt 的 Swift 对照：虎牙直播站点（平台标识、清晰度映射、分类/房间解析与可用线路筛除）。
let HUYA_LIVE_SITE_ID = "HUYA"

struct HuyaLiveSiteSpec: Equatable {
    var siteId: String = HUYA_LIVE_SITE_ID
    var roomId: String
    var title: String
    var streamUrl: String?
    var quality: String
    var categories: [String]
    var isAvailable: Bool
}

func resolveHuyaLiveSiteSpec(roomId: String, title: String, streamUrl: String?, quality: String, categories: [String]) -> HuyaLiveSiteSpec {
    let trimmed = streamUrl?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let upper = quality.uppercased()
    let mapped: String = ["ORIGIN", "HIGH", "LOW"].contains(upper) ? upper : "HIGH"
    return HuyaLiveSiteSpec(roomId: roomId, title: title, streamUrl: trimmed.isEmpty ? nil : trimmed, quality: mapped, categories: categories, isAvailable: !roomId.isEmpty && !trimmed.isEmpty)
}

func shouldUseHuyaLiveSite(platform: String) -> Bool { platform.uppercased() == HUYA_LIVE_SITE_ID }