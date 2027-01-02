import Foundation

/// 上游 web/IsolatedWebBrowserActivity.kt 的 Swift 对照：隔离网页浏览器跳转白名单（10 个 handler 标志位：视频/空间/直播/动态视频/番剧/音乐/赛事/合集/原生链接/额外动作的组合位掩码）。
let WEB_HANDLER_FLAG_NAMES: [String] = [
    "VIDEO", "SPACE", "LIVE", "DYNAMIC", "BANGUMI", "MUSIC", "MATCH", "ARTICLE_COLLECTION", "NATIVE_LINK", "EXTRA_ACTION",
]

func buildWebHandlerFlagsSpec(video: Bool, space: Bool, live: Bool, dynamicVideo: Bool, bangumi: Bool, music: Bool, match: Bool, collection: Bool, nativeLink: Bool, extra: Bool) -> Int {
    let values = [video, space, live, dynamicVideo, bangumi, music, match, collection, nativeLink, extra]
    var flags = 0
    for (index, enabled) in values.enumerated() where enabled { flags |= (1 << index) }
    return flags
}

func isWebHandlerFlagAllowedSpec(flags: Int, target: String) -> Bool {
    guard let index = WEB_HANDLER_FLAG_NAMES.firstIndex(of: target) else { return false }
    return (flags & (1 << index)) != 0
}

func webHandlerFallbackActionSpec(target: String) -> String {
    switch target {
    case "VIDEO", "DYNAMIC": return "OPEN_VIDEO"
    case "SPACE": return "OPEN_USER"
    case "LIVE": return "OPEN_LIVE"
    case "BANGUMI": return "OPEN_BANGUMI"
    case "MUSIC": return "OPEN_MUSIC"
    case "MATCH": return "OPEN_MATCH"
    case "ARTICLE_COLLECTION": return "OPEN_COLLECTION"
    default: return "OPEN_EXTERNAL"
    }
}