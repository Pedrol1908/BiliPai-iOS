import Foundation

/// 上游 plugin/js/ExternalMediaPlayerScreen.kt 的 Swift 对照：外部播放器画面（媒体源组装、音轨合并、外挂字幕默认轨道、错误浮层与备用线路切换）。
struct ExternalMediaStreamSpec: Equatable {
    var url: String
    var mimeType: String?
    var audioUrl: String?
    var subtitleUrl: String?
    var subtitleLanguage: String
    var subtitleLabel: String?
    var headers: [String: String]
}

struct ExternalMediaPlayerSpec: Equatable {
    var url: String?
    var resolvedMimeType: String
    var mergedAudio: Bool
    var hasDefaultSubtitle: Bool
    var subtitleLanguage: String
    var headerCount: Int
    var canReResolve: Bool
    var hasFallbackLine: Bool
}

func resolveExternalMediaStreamMimeType(url: String, mimeHint: String?) -> String {
    let lower = url.lowercased()
    if lower.contains(".m3u8") { return "application/x-mpegURL" }
    if lower.contains(".mpd") { return "application/dash+xml" }
    let hint = mimeHint?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return hint.isEmpty ? "video/mp4" : hint
}

func resolveExternalMediaPlayerSpec(title: String, stream: ExternalMediaStreamSpec?, hasFallbackLine: Bool, canReResolve: Bool) -> ExternalMediaPlayerSpec {
    guard let stream = stream else {
        return ExternalMediaPlayerSpec(url: nil, resolvedMimeType: "", mergedAudio: false, hasDefaultSubtitle: false, subtitleLanguage: "und", headerCount: 0, canReResolve: canReResolve, hasFallbackLine: hasFallbackLine)
    }
    let trimmedUrl = stream.url.trimmingCharacters(in: .whitespacesAndNewlines)
    let audio = stream.audioUrl?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let subtitle = stream.subtitleUrl?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let lang = (stream.subtitleLanguage.trimmingCharacters(in: .whitespacesAndNewlines)).isEmpty ? "und" : stream.subtitleLanguage
    return ExternalMediaPlayerSpec(url: trimmedUrl.isEmpty ? nil : trimmedUrl, resolvedMimeType: trimmedUrl.isEmpty ? "" : resolveExternalMediaStreamMimeType(url: trimmedUrl, mimeHint: stream.mimeType), mergedAudio: !audio.isEmpty, hasDefaultSubtitle: !subtitle.isEmpty, subtitleLanguage: lang, headerCount: stream.headers.count, canReResolve: canReResolve, hasFallbackLine: hasFallbackLine)
}

func externalMediaErrorPrimaryActionTitle(canReResolve: Bool) -> String { canReResolve ? "重新解析" : "重试" }