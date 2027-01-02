import Foundation

/// 上游 dynamic/components/DynamicLinkCard.kt 的 Swift 对照：动态附加内容卡片（默认可点 = jumpUrl 非空或投票 ID 非空；内边距 Small+Micro、封面与文本区同距、文本列 ExtraSmall 间距；label 非空才显示强调色 labelSmall 单行；标题空按类型回退 视频/链接/直播/图文/音乐/商品/投票/预约/赛事/充电专属抽奖/内容已失效 等文案且 2 行省略；有封面时 宽=TripleXL+DoubleXL+XS+Micro 高=TripleXL+Small+Micro 裁剪，无封面用 TripleXL+Small+Micro 方形占位加 ExtraLarge 图标；赛事行 双方 26dp logo 圆形、比分空依次回退 centerLabel 与 VS、比分与居中说明同时非空时下方再显示居中说明）。
let DYNAMIC_LINK_CARD_FALLBACK_TITLES: [String: String] = [
    "LINK_CARD_TYPE_UGC": "视频",
    "LINK_CARD_TYPE_COMMON": "链接",
    "LINK_CARD_TYPE_LIVE": "直播",
    "LINK_CARD_TYPE_OPUS": "图文",
    "LINK_CARD_TYPE_MUSIC": "音乐",
    "LINK_CARD_TYPE_GOODS": "商品",
    "LINK_CARD_TYPE_VOTE": "投票",
    "LINK_CARD_TYPE_RESERVE": "预约",
    "LINK_CARD_TYPE_MATCH": "赛事",
    "LINK_CARD_TYPE_UPOWER_LOTTERY": "充电专属抽奖",
    "LINK_CARD_TYPE_ITEM_NULL": "内容已失效"
]

let DYNAMIC_LINK_CARD_COVER_SPACING_UNITS: Float = 12
let DYNAMIC_LINK_CARD_FALLBACK_COVER_SIDE_UNITS: Float = 11
let DYNAMIC_LINK_CARD_FALLBACK_ICON_UNITS: Float = 6
let DYNAMIC_LINK_CARD_MATCH_LOGO_DP: Float = 26
let DYNAMIC_LINK_CARD_TITLE_MAX_LINES = 2

func shouldEnableDynamicLinkCardClickSpec(jumpUrl: String, hasVoteId: Bool) -> Bool {
    !jumpUrl.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || hasVoteId
}

func resolveDynamicLinkCardFallbackTitleSpec(type: String) -> String {
    DYNAMIC_LINK_CARD_FALLBACK_TITLES[type] ?? "链接"
}

func resolveDynamicLinkCardTitleSpec(title: String, type: String) -> String {
    let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? resolveDynamicLinkCardFallbackTitleSpec(type: type) : title
}

func resolveDynamicLinkCardCoverKindSpec(coverNonBlank: Bool) -> String {
    coverNonBlank ? "cover" : "placeholder"
}

func resolveDynamicLinkCardMatchScoreTextSpec(leftScore: String, centerLabel: String) -> String {
    let s = leftScore.trimmingCharacters(in: .whitespacesAndNewlines)
    if !s.isEmpty { return leftScore }
    let c = centerLabel.trimmingCharacters(in: .whitespacesAndNewlines)
    return c.isEmpty ? "VS" : centerLabel
}

func shouldShowDynamicLinkCardMatchCenterLabelSpec(leftScore: String, centerLabel: String) -> Bool {
    !leftScore.trimmingCharacters(in: .whitespaces).isEmpty && !centerLabel.trimmingCharacters(in: .whitespaces).isEmpty
}

func shouldShowDynamicLinkCardLabelSpec(label: String) -> Bool {
    !label.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

func resolveDynamicLinkCardTitleFontWeightSpec() -> String {
    "medium"
}

func resolveDynamicLinkCardSurfaceTonalElevationSpec() -> Float {
    0
}

func defaultDynamicLinkCardClickEnabledSpec(jumpUrl: String, voteId: String?) -> Bool {
    shouldEnableDynamicLinkCardClickSpec(jumpUrl: jumpUrl, hasVoteId: voteId != nil)
}