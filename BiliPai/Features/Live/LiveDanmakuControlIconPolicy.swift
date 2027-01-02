import Foundation

/// 上游 live/components/LiveDanmakuControlIcon.kt 的 Swift 对照：直播弹幕入口复用普通视频字形，保留独立开启/关闭状态（E803/E802、22dp）。
let LIVE_DANMAKU_GLYPH_ENABLED = "\u{E803}"
let LIVE_DANMAKU_GLYPH_DISABLED = "\u{E802}"

struct LiveDanmakuControlIconSpec: Equatable {
    var glyph: String
    var description: String
    var sizeDp: Int = 22
    var tintHexWhite: Bool = true
}

func resolveLiveDanmakuControlIconSpec(enabled: Bool = true) -> LiveDanmakuControlIconSpec {
    LiveDanmakuControlIconSpec(glyph: enabled ? LIVE_DANMAKU_GLYPH_ENABLED : LIVE_DANMAKU_GLYPH_DISABLED, description: enabled ? "关闭弹幕" : "开启弹幕")
}

func toggledLiveDanmakuEnabled(_ current: Bool) -> Bool { !current }