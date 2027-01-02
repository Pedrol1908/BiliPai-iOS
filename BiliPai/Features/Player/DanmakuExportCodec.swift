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
        out += "  <chatserver>\(DANMAKU_XML_CHAT_SERVER)</chatserver>\n"
        out += "  <chatid>\(cid)</chatid>\n"
        out += "  <mission>0</mission>\n"
        out += "  <maxlimit>\(items.count)</maxlimit>\n"
        out += "  <state>0</state>\n"
        out += "  <real_name>0</real_name>\n"
        out += "  <source>k-v</source>\n"
        for item in items.sorted(by: { $0.progress < $1.progress }) {
            let raw = item.content.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !raw.isEmpty else { continue }
            let time = resolveDanmakuExportTimeSecondsSpec(showAtTimeMs: Int64(max(0, item.progress)))
            let mode = resolveDanmakuXmlModeSpec(layerType: layerType(for: item.mode))
            let rgb = Int(resolveDanmakuRgb24Spec(UInt32(item.color)))
            let userHash = resolveDanmakuUserHashSpec(String(item.id))
            out += "  <d p=\"\(time),\(mode),\(item.fontSize),\(rgb),0,0,0,\(userHash)\">\(escapeDanmakuXmlSpec(raw))</d>\n"
        }
        out += "</i>\n"
        return out
    }

    static func encodeASS(title: String, items: [DanmakuItem], width: Int = 1920, height: Int = 1080) -> String {
        let sorted = items.sorted { $0.progress < $1.progress }
        let baseFont = DANMAKU_EXPORT_ASS_BASE_FONT_SIZE
        let lineHeight = DANMAKU_EXPORT_ASS_LINE_HEIGHT
        let maxTracks = resolveDanmakuAssMaxTrackCountSpec(height: height)
        var scrollEnds = [Int64](repeating: 0, count: maxTracks)
        var topEnds = [Int64](repeating: 0, count: maxTracks)
        var bottomEnds = [Int64](repeating: 0, count: maxTracks)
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
            let layer = layerType(for: item.mode)
            let duration = Int(resolveDanmakuAssDurationMsSpec(layerType: layer))
            let end = start + duration
            let colorTag = resolveDanmakuAssColorTagSpec(rgb24: resolveDanmakuRgb24Spec(UInt32(item.color)))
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
                let estWidth = resolveDanmakuAssEstimatedWidthSpec(text: raw)
                overrideTag = "{\\an7\\move(\(-estWidth),\(y),\(width),\(y))\(colorTag)}"
            default:
                let track = allocate(&scrollEnds, start: start, end: end)
                let y = 24 + track * lineHeight
                let estWidth = resolveDanmakuAssEstimatedWidthSpec(text: raw)
                overrideTag = "{\\an7\\move(\(width),\(y),\(-estWidth),\(y))\(colorTag)}"
            }
            out += "Dialogue: 0,\(assTime(start)),\(assTime(end)),Default,,0,0,0,,\(overrideTag)\(escaped)\n"
        }
        return out
    }

    private static func layerType(for mode: Int) -> String {
        switch mode {
        case 4: return "BOTTOM"
        case 5: return "TOP"
        case 6: return "REVERSE"
        default: return "NORMAL"
        }
    }

    private static func allocate(_ ends: inout [Int64], start: Int, end: Int) -> Int {
        allocateAssTrackSpec(endTimes: &ends, startMs: Int64(start), endMs: Int64(end))
    }

    private static func assTime(_ ms: Int) -> String {
        formatAssTimestampSpec(Int64(ms))
    }

    private static func escapeASS(_ text: String) -> String {
        text.replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "{", with: "\\{")
            .replacingOccurrences(of: "}", with: "\\}")
            .replacingOccurrences(of: "\n", with: "\\N")
    }
}