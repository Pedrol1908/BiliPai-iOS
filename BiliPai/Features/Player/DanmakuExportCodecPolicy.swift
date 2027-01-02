import Foundation

/// 上游 video/danmaku/DanmakuExportCodec.kt 的 Swift 对照：弹幕导出编解码（XML/ASS 两格式扩展名与 MIME、B 站 XML 头/模式 4/5/6/1/字号 25×0.5..2.5/颜色 24 位/空 hash→0/时间 %.3f；ASS 46/54/轨道数 (高/2)/54/顶底 4s 其余 8s/颜色重排 BBGGRR/滚屏估宽 len×46×0.65/轨道分配与时间戳 H:MM:SS.cc；文件名清洗 64 字与 Downloads/BiliPai/Danmaku 路径；XML 与 ASS 转义）。
struct DanmakuExportFormatSpec: Equatable {
    let id: String
    let fileExtension: String
    let mimeType: String
    let label: String
}

let DANMAKU_EXPORT_XML_FORMAT = DanmakuExportFormatSpec(id: "XML", fileExtension: "xml", mimeType: "application/xml", label: "XML")
let DANMAKU_EXPORT_ASS_FORMAT = DanmakuExportFormatSpec(id: "ASS", fileExtension: "ass", mimeType: "text/plain", label: "ASS")
let DANMAKU_XML_CHAT_SERVER = "chat.bilibili.com"
let DANMAKU_EXPORT_ASS_BASE_FONT_SIZE = 46
let DANMAKU_EXPORT_ASS_LINE_HEIGHT = 54
let DANMAKU_EXPORT_TOP_BOTTOM_DURATION_MS: Int64 = 4_000
let DANMAKU_EXPORT_SCROLL_DURATION_MS: Int64 = 8_000
let DANMAKU_EXPORT_ASS_CHAR_WIDTH_FACTOR: Float = 0.65
let DANMAKU_EXPORT_ASS_TOP_MARGIN = 24
let DANMAKU_EXPORT_DIRECTORY = "Downloads/BiliPai/Danmaku"
let DANMAKU_EXPORT_FILE_BASE_MAX_LENGTH = 64

struct DanmakuExportItemSpec: Equatable {
    let showAtTimeMs: Int64
    let text: String
    let mergedOriginalText: String?
    let layerType: String
    let textSizeScale: Float
    let textColor: UInt32?
    let userHash: String
    let pool: Int
    let danmakuId: String
}

func resolveDanmakuXmlModeSpec(layerType: String) -> Int {
    switch layerType {
    case "BOTTOM": return 4
    case "TOP": return 5
    case "REVERSE": return 6
    default: return 1
    }
}

func resolveDanmakuXmlFontSizeSpec(textSizeScale: Float) -> Int {
    Int((25 * min(max(textSizeScale, 0.5), 2.5)).rounded())
}

func resolveDanmakuExportTimeSecondsSpec(showAtTimeMs: Int64) -> String {
    String(format: "%.3f", Double(max(showAtTimeMs, 0)) / 1000.0)
}

func resolveDanmakuRgb24Spec(_ color: UInt32?) -> UInt32 {
    (color ?? 0xFFFFFF) & 0xFFFFFF
}

func resolveDanmakuUserHashSpec(_ userHash: String) -> String {
    userHash.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "0" : userHash
}

func resolveDanmakuAssDurationMsSpec(layerType: String) -> Int64 {
    (layerType == "TOP" || layerType == "BOTTOM") ? DANMAKU_EXPORT_TOP_BOTTOM_DURATION_MS : DANMAKU_EXPORT_SCROLL_DURATION_MS
}

func resolveDanmakuAssMaxTrackCountSpec(height: Int) -> Int {
    max((height / 2) / DANMAKU_EXPORT_ASS_LINE_HEIGHT, 1)
}

func resolveDanmakuAssColorTagSpec(rgb24: UInt32) -> String {
    if rgb24 == 0xFFFFFF { return "" }
    let r = (rgb24 >> 16) & 0xFF
    let g = (rgb24 >> 8) & 0xFF
    let b = rgb24 & 0xFF
    return String(format: "\\c&H%02X%02X%02X&", b, g, r)
}

func resolveDanmakuAssEstimatedWidthSpec(text: String, baseFontSize: Int = DANMAKU_EXPORT_ASS_BASE_FONT_SIZE) -> Int {
    max(Int((Float(text.count) * Float(baseFontSize) * DANMAKU_EXPORT_ASS_CHAR_WIDTH_FACTOR).rounded()), baseFontSize)
}

func formatAssTimestampSpec(_ ms: Int64) -> String {
    let totalCentis = max(ms, 0) / 10
    let centis = totalCentis % 100
    let totalSec = totalCentis / 100
    let sec = totalSec % 60
    let totalMin = totalSec / 60
    let min = totalMin % 60
    let hour = totalMin / 60
    return String(format: "%d:%02d:%02d.%02d", hour, min, sec, centis)
}

func allocateAssTrackSpec(endTimes: inout [Int64], startMs: Int64, endMs: Int64) -> Int {
    for i in endTimes.indices where endTimes[i] <= startMs {
        endTimes[i] = endMs
        return i
    }
    var earliestIndex = 0
    if endTimes.count > 1 {
        for i in 1..<endTimes.count where endTimes[i] < endTimes[earliestIndex] {
            earliestIndex = i
        }
    }
    if !endTimes.isEmpty { endTimes[earliestIndex] = endMs }
    return earliestIndex
}

func escapeDanmakuXmlSpec(_ text: String) -> String {
    var out = ""
    for scalar in text.unicodeScalars {
        switch scalar {
        case "&": out += "&amp;"
        case "<": out += "&lt;"
        case ">": out += "&gt;"
        case "\"": out += "&quot;"
        case "'": out += "&apos;"
        default:
            let v = scalar.value
            if v == 9 || v == 10 || v == 13 || v >= 0x20 { out.unicodeScalars.append(scalar) }
        }
    }
    return out
}

func escapeDanmakuAssSpec(_ text: String) -> String {
    text.replacingOccurrences(of: "\\", with: "\\\\")
        .replacingOccurrences(of: "{", with: "\\{")
        .replacingOccurrences(of: "}", with: "\\}")
        .replacingOccurrences(of: "\r\n", with: "\\N")
        .replacingOccurrences(of: "\n", with: "\\N")
        .replacingOccurrences(of: "\r", with: "\\N")
}

func sanitizeDanmakuExportFileBaseSpec(_ fileNameBase: String) -> String {
    let cleaned = fileNameBase.replacingOccurrences(of: "[\\\\/:*?\"<>|\\r\\n]+", with: "_", options: .regularExpression)
        .trimmingCharacters(in: .whitespacesAndNewlines)
    let limited = cleaned.count > DANMAKU_EXPORT_FILE_BASE_MAX_LENGTH ? String(cleaned.prefix(DANMAKU_EXPORT_FILE_BASE_MAX_LENGTH)) : cleaned
    return limited.isEmpty ? "danmaku" : limited
}

func resolveDanmakuExportRelativePathSpec(fileNameBase: String, format: DanmakuExportFormatSpec) -> String {
    "\(DANMAKU_EXPORT_DIRECTORY)/\(sanitizeDanmakuExportFileBaseSpec(fileNameBase)).\(format.fileExtension)"
}