import Foundation

/// 上游 bangumi/ui/player/BangumiEpisodeBadge.kt 的 Swift 对照：选集权限角标样式（会员用独立图标、限免/免费用免费色、预告次要色、其余强调色）。
enum BangumiEpisodeBadgeKind: String, Equatable {
    case vipIcon = "VIP_ICON"
    case free = "FREE"
    case preview = "PREVIEW"
    case accent = "ACCENT"
}

struct BangumiEpisodeBadgeStyle: Equatable {
    var kind: BangumiEpisodeBadgeKind
    var text: String
    var usesIcon: Bool = false
    var iconSizeDp: Int = 16
    var followsSelectedTint: Bool = false
    var maxLines: Int = 1
}

func resolveBangumiEpisodeBadgeStyle(_ label: String) -> BangumiEpisodeBadgeStyle? {
    let trimmed = label.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.isEmpty { return nil }
    if trimmed == "会员" { return BangumiEpisodeBadgeStyle(kind: .vipIcon, text: trimmed, usesIcon: true, iconSizeDp: 16) }
    if trimmed == "限免" || trimmed == "免费" { return BangumiEpisodeBadgeStyle(kind: .free, text: trimmed) }
    if trimmed == "预告" { return BangumiEpisodeBadgeStyle(kind: .preview, text: trimmed) }
    return BangumiEpisodeBadgeStyle(kind: .accent, text: trimmed)
}

func shouldTintBangumiEpisodeBadgeBySelection(_ style: BangumiEpisodeBadgeStyle) -> Bool {
    style.followsSelectedTint
}