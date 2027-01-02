import Foundation

/// 上游 video/subtitle/PiliSubtitleTools.kt 的 Swift 对照：Pili 字幕工具（外部选中标记、校准上限 3600 字符、30 样本上限与 SAF 保存门控）。
let PILI_SUBTITLE_CALIBRATION_MAX_CHARS = 3_600
let PILI_SUBTITLE_SAMPLE_MAX_COUNT = 30

struct PiliSubtitleToolsSpec: Equatable {
    var externalSelected: Bool
    var selectedTrackKey: String?
    var canLoadSubtitle: Bool
    var canSaveSubtitle: Bool
    var rendersAcquiredTracks: Bool
    var acquisitionActive: Bool
    var isFullscreen: Bool
}

func resolvePiliSubtitleToolsSpec(selectedTrackKey: String?, nativeTrackCount: Int, acquireNativeSubtitles: Bool, nativeTracksKnown: Bool, acquisitionActive: Bool, isFullscreen: Bool, hasSafSaveTarget: Bool) -> PiliSubtitleToolsSpec {
    let key = selectedTrackKey?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let external = !key.isEmpty
    return PiliSubtitleToolsSpec(externalSelected: external, selectedTrackKey: external ? key : nil, canLoadSubtitle: !external, canSaveSubtitle: (external || nativeTrackCount > 0) && hasSafSaveTarget, rendersAcquiredTracks: acquireNativeSubtitles && nativeTracksKnown, acquisitionActive: acquisitionActive, isFullscreen: isFullscreen)
}

func piliSubtitleDocumentName(bvid: String, cid: Int64, language: String) -> String {
    let lang = language.trimmingCharacters(in: .whitespacesAndNewlines)
    return "\(bvid)_\(cid)_\(lang.isEmpty ? "und" : lang).srt"
}