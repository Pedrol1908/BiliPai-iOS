import Foundation

/// 上游 plugin/js/ExternalMediaDanmaku.kt 的 Swift 对照：JS 插件弹幕条目映射与颜色解析。
struct ExternalJsDanmuComment: Equatable {
    var text: String = ""
    var timeMs: Int64 = 0
    var mode: String = ""
    var color: String?
}

enum ExternalDanmakuLayer: Equatable {
    case scroll, top, bottom
}

struct ExternalDanmakuItem: Equatable {
    var danmakuId: Int64 = 0
    var text: String = ""
    var showAtTime: Int64 = 0
    var layerType: ExternalDanmakuLayer = .scroll
    var textColor: Int? = nil
    var textSizeScale: Float = 1
}

enum ExternalMediaDanmakuPolicy {
    static func mapJsDanmuCommentsToItems(comments: [ExternalJsDanmuComment]) -> [ExternalDanmakuItem] {
        var result: [ExternalDanmakuItem] = []
        for (index, comment) in comments.enumerated() {
            let text = comment.text.trimmingCharacters(in: .whitespacesAndNewlines)
            if text.isEmpty { continue }
            let mode = comment.mode.lowercased()
            let layer: ExternalDanmakuLayer
            if mode == "top" { layer = .top } else if mode == "bottom" { layer = .bottom } else { layer = .scroll }
            result.append(ExternalDanmakuItem(danmakuId: Int64(index + 1), text: text, showAtTime: max(0, comment.timeMs), layerType: layer, textColor: comment.color.flatMap { parseJsDanmuColorInt($0) }, textSizeScale: 1))
        }
        return result
    }

    /// 支持 `#RRGGBB`、`#AARRGGBB` 与十进制整数；解析失败返回 nil。
    static func parseJsDanmuColorInt(_ raw: String) -> Int? {
        let value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if value.isEmpty { return nil }
        if value.hasPrefix("#") {
            let hex = String(value.dropFirst())
            if hex.count == 6 {
                guard let number = Int(hex, radix: 16) else { return nil }
                return 0xFF000000 | number
            }
            if hex.count == 8 {
                guard let number = Int(hex, radix: 16) else { return nil }
                return number
            }
            return nil
        }
        return Int(value)
    }
}