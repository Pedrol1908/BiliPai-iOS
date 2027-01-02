import Foundation

/// 上游 dynamic/components/VideoCards.kt 的 Swift 对照：动态视频卡（封面 URL 规范化：https 原样、http 升级、// 补 https、其余补 https://、空返回空；Referer 固定 www.bilibili.com 与小卡复用大卡）。
let DYNAMIC_VIDEO_CARD_REFERER = "https://www.bilibili.com/"

func normalizeDynamicCoverUrlSpec(_ rawCover: String) -> String {
    let raw = rawCover.trimmingCharacters(in: .whitespacesAndNewlines)
    if raw.isEmpty { return "" }
    if raw.hasPrefix("https://") { return raw }
    if raw.hasPrefix("http://") { return "https://" + raw.dropFirst("http://".count) }
    if raw.hasPrefix("//") { return "https:" + raw }
    return "https://" + raw
}

func resolveDynamicVideoCardRedirectSizeSpec(isSmall: Bool) -> String {
    isSmall ? "SMALL_REDIRECTS_TO_LARGE" : "LARGE"
}