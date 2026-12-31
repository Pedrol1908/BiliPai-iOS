import Foundation

enum DanmakuExportFormat: String, CaseIterable, Identifiable {
    case xml = "XML"
    case ass = "ASS"
    var id: String { rawValue }
    var fileExtension: String { self == .xml ? "xml" : "ass" }
}

/// 弹幕导出编解码（对齐上游 DanmakuExportCodec：B 站 XML 与 ASS 字幕）
enum DanmakuExportCodec {
    static func encodeXML(cid: Int, items: [DanmakuItem]) -> String {
        var out = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<i>\n"
        out += "  <chatserver>chat.bilibili.com</chatserver>\n"
        out += "  <chatid>\(cid)</chatid>\n"
        out += "  <mission>0</mission>\n"
        out += "  <maxlimit>\(items.count)</maxlimit>\n"
        out += "  <state>0</state>\n"
        out += "  <real_name>0</real_name>\n"
        out += "  <source>k-v</source>\n"
        for item in items.sorted(by: { $0.progress < $1.progress }) {
            let raw = item.content.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !raw.isEmpty else { continue }
            let time = String(format: "%.3f", Double(max(0, item.progress)) / 1000.0)
            let mode: Int
            switch item.mode {
            case 4: mode = 4
            case 5: mode = 5
            case 6: mode = 6
            default: mode = 1
            }
            let rgb = Int(item.color & 0xFFFFFF)
            out += "  <d p=\"\(time),\(mode),\(item.fontSize),\(rgb),0,0,0,\(item.id)\">\(escapeXML(raw))</d>\n"
        }
        out += "</i>\n"
        return out
    }

    static func encodeASS(title: String, items: [DanmakuItem], width: Int = 1920, height: Int = 1080) -> String {
        let sorted = items.sorted { $0.progress < $1.progress }
        let baseFont = 46
        let lineHeight = 54
        let maxTracks = max(1, height / 2 / lineHeight)
        var scrollEnds = [Int](repeating: 0, count: maxTracks)
        var topEnds = [Int](repeating: 0, count: maxTracks)
        var bottomEnds = [Int](repeating: 0, count: maxTracks)
        var out = "[Script Info]\n"
        out += "Title: \(title.replacingOccurrences(of: "\n", with: " "))\n"
        out += "ScriptType: v4.00+\nPlayResX: \(width)\nPlayResY: \(height)\nScaledBorderAndShadow: yes\n\n"
        out += "[V4+ Styles]\n"
        out += "Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding\n"
        out += "Style: Default,Sans,\(baseFont),&H00FFFFFF,&H00FFFFFF,&H00000000,&H80000000,0,0,0,0,100,100,0,0,1,2,0,2,20,20,20,1\n\n"
        out += "[Events]\nFormat: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text\n"
        for item in sorted {
            let raw = item.content.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !raw.isEmpty else { continue }
            let start = max(0, item.progress)
            let duration = (item.mode == 4 || item.mode == 5) ? 4000 : 8000
            let end = start + duration
            let rgb = Int(item.color & 0xFFFFFF)
            var colorTag = ""
            if rgb != 0xFFFFFF {
                let r = (rgb >> 16) & 0xFF
                let g = (rgb >> 8) & 0xFF
                let b = rgb & 0xFF
                colorTag = String(format: "\\c&H%02X%02X%02X&", b, g, r)
            }
            let escaped = escapeASS(raw)
            let overrideTag: String
            switch item.mode {
            case 5:
                let track = allocate(&topEnds, start: start, end: end)
                let y = 24 + track * lineHeight
                overrideTag = "{\\an8\\pos(\(width / 2),\(y))\(colorTag)}"
            case 4:
                let track = allocate(&bottomEnds, start: start, end: end)
                let y = height - 24 - track * lineHeight
                overrideTag = "{\\an2\\pos(\(width / 2),\(y))\(colorTag)}"
            case 6:
                let track = allocate(&scrollEnds, start: start, end: end)
                let y = 24 + track * lineHeight
                let estWidth = max(baseFont, Int(Double(raw.count) * Double(baseFont) * 0.65))
                overrideTag = "{\\an7\\move(\(-estWidth),\(y),\(width),\(y))\(colorTag)}"
            default:
                let track = allocate(&scrollEnds, start: start, end: end)
                let y = 24 + track * lineHeight
                let estWidth = max(baseFont, Int(Double(raw.count) * Double(baseFont) * 0.65))
                overrideTag = "{\\an7\\move(\(width),\(y),\(-estWidth),\(y))\(colorTag)}"
            }
            out += "Dialogue: 0,\(assTime(start)),\(assTime(end)),Default,,0,0,0,,\(overrideTag)\(escaped)\n"
        }
        return out
    }

    private static func allocate(_ ends: inout [Int], start: Int, end: Int) -> Int {
        if let idx = ends.firstIndex(where: { $0 <= start }) {
            ends[idx] = end
            return idx
        }
        if let minIdx = ends.indices.min(by: { ends[$0] < ends[$1] }) {
            ends[minIdx] = end
            return minIdx
        }
        return 0
    }

    private static func assTime(_ ms: Int) -> String {
        let cs = max(0, ms) / 10
        let h = cs / 360000
        let m = (cs / 6000) % 60
        let s = (cs / 100) % 60
        let c = cs % 100
        return String(format: "%d:%02d:%02d.%02d", h, m, s, c)
    }

    private static func escapeXML(_ text: String) -> String {
        text.replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
            .replacingOccurrences(of: "\"", with: "&quot;")
            .replacingOccurrences(of: "'", with: "&apos;")
    }

    private static func escapeASS(_ text: String) -> String {
        text.replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "{", with: "\\{")
            .replacingOccurrences(of: "}", with: "\\}")
            .replacingOccurrences(of: "\n", with: "\\N")
    }
}
