import Foundation

/// 上游 download/DownloadSubtitleAssetService.kt 的 Swift 对照：下载字幕资产（词级时间戳与字幕条记录、轨道条目 trackKey/id/idStr/lan、取消透传与清单文件保存）。
struct LocalSubtitleWordRecordSpec: Equatable {
    var text: String
    var startMs: Int64
    var endMs: Int64
}

struct LocalSubtitleCueRecordSpec: Equatable {
    var startMs: Int64
    var endMs: Int64
    var content: String
    var words: [LocalSubtitleWordRecordSpec] = []
}

struct LocalSubtitleTrackEntrySpec: Equatable {
    var trackKey: String
    var id: Int64 = 0
    var idStr: String = ""
    var lan: String = ""
    var languageLabel: String = ""
}

func resolveLocalSubtitleCueRecord(startMs: Int64, endMs: Int64, content: String, words: [(text: String, startMs: Int64, endMs: Int64)]) -> LocalSubtitleCueRecordSpec {
    let cleanWords = words.map { LocalSubtitleWordRecordSpec(text: $0.text, startMs: min($0.startMs, $0.endMs), endMs: max($0.startMs, $0.endMs)) }
    return LocalSubtitleCueRecordSpec(startMs: min(startMs, endMs), endMs: max(startMs, endMs), content: content, words: cleanWords)
}

func resolveLocalSubtitleTrackKey(idStr: String, lan: String, id: Int64) -> String {
    if !idStr.isEmpty { return "id:\(idStr)" }
    if !lan.isEmpty { return "lan:\(lan)" }
    return "id:\(id)"
}

func shouldPropagateSubtitleDownloadCancellation() -> Bool { true }