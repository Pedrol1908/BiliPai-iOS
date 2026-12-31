import Foundation

/// 上游 LiveDanmakuInfoPolicy.kt 的 Swift 对照：直播弹幕完整字段 JSON 与勋章解析。
struct LiveMessageMedal: Codable, Equatable {
    let name: String
    let level: Int
    let color: Int
}

struct LiveDanmakuItem: Codable, Equatable {
    var text: String = ""
    var medal: LiveMessageMedal? = nil
    var medalName: String = ""
    var medalLevel: Int = 0
    var medalColor: Int = 0
}

enum LiveDanmakuInfoPolicy {
    static func encodeLiveDanmakuInfo(_ item: LiveDanmakuItem) -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(item), let string = String(data: data, encoding: .utf8) else { return "{}" }
        return string
    }

    static func resolveLiveMessageMedal(_ item: LiveDanmakuItem) -> LiveMessageMedal? {
        if let medal = item.medal { return medal }
        guard !item.medalName.isEmpty, item.medalLevel > 0 else { return nil }
        let color = item.medalColor == 0 ? 0 : (item.medalColor | 0xFF000000)
        return LiveMessageMedal(name: item.medalName, level: item.medalLevel, color: color)
    }
}