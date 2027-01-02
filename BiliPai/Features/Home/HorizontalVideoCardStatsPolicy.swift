import Foundation

/// 上游 home/components/cards/HorizontalVideoCardStats.kt 的 Swift 对照：横向视频卡数据行（播放/字幕图标 + 统计文本、FlowRow 自适应换行、文本测量缓存按字体/密度/方向取键）。
struct HorizontalVideoCardStatsSpec: Equatable {
    var showsPlayCount: Bool
    var showsSubtitleBadge: Bool
    var playCountText: String
    var subtitleText: String
    var wrapsAdaptively: Bool = true
    var textTruncationMode: String = "tail"
    var reusesTextMeasurerCache: Bool = true
}

func resolveHorizontalVideoCardStatsSpec(playCount: Int?, hasSubtitles: Bool, subtitleLabel: String?) -> HorizontalVideoCardStatsSpec {
    let playText: String
    if let playCount = playCount, playCount >= 0 {
        if playCount >= 10000 { playText = String(format: "%.1f万", Double(playCount) / 10000).replacingOccurrences(of: ".0万", with: "万") } else { playText = "\(playCount)" }
    } else { playText = "" }
    let subLabel = subtitleLabel?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return HorizontalVideoCardStatsSpec(showsPlayCount: !playText.isEmpty, showsSubtitleBadge: hasSubtitles, playCountText: playText, subtitleText: subLabel)
}

func resolveHorizontalVideoCardStatCacheKey(fontSize: Float, density: Float, rtl: Bool) -> String {
    String(format: "%.2f|%.2f|%@", fontSize, density, rtl ? "rtl" : "ltr")
}