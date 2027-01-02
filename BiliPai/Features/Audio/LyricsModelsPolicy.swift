import Foundation

/// 上游 audio/lyrics/LyricsModels.kt 的 Swift 对照：歌词模型（±10000ms 偏移上限、6 种来源、Span/Line/Document 默认值、offset 钳制、查询与候选模型）。
let LYRIC_OFFSET_LIMIT_MS: Int64 = 10_000

enum LyricSourceSpec: String, Equatable, CaseIterable {
    case bilibili = "BILIBILI"
    case local = "LOCAL"
    case netease = "NETEASE"
    case qqMusic = "QQ_MUSIC"
    case kugou = "KUGOU"
    case manual = "MANUAL"
}

struct LyricSpanSpec: Equatable {
    let text: String
    let startTimeMs: Int64
    let endTimeMs: Int64
}

struct LyricLineSpec: Equatable {
    let startTimeMs: Int64
    let endTimeMs: Int64
    let text: String
    var translations: [String] = []
    var romanization: String? = nil
    var spans: [LyricSpanSpec] = []
}

struct LyricDocumentSpec: Equatable {
    var metadata: [String: String] = [:]
    var lines: [LyricLineSpec] = []
    var source: LyricSourceSpec = .bilibili
    var remoteId: String? = nil
    var offsetMs: Int64 = 0
    var manuallySelected: Bool = false
    var fetchedAtMs: Int64 = 0
}

func withLyricOffsetSpec(_ document: LyricDocumentSpec, offsetMs: Int64) -> LyricDocumentSpec {
    var copy = document
    copy.offsetMs = min(max(offsetMs, -LYRIC_OFFSET_LIMIT_MS), LYRIC_OFFSET_LIMIT_MS)
    return copy
}

struct LyricQuerySpec: Equatable {
    let title: String
    let artist: String
    let durationMs: Int64
    let originalTitle: String
    let artistIsUploader: Bool
}

func makeLyricQuerySpec(title: String, artist: String, durationMs: Int64, originalTitle: String? = nil, artistIsUploader: Bool = false) -> LyricQuerySpec {
    LyricQuerySpec(title: title, artist: artist, durationMs: durationMs, originalTitle: originalTitle ?? title, artistIsUploader: artistIsUploader)
}

struct LyricCandidateSpec: Equatable {
    let source: LyricSourceSpec
    let remoteId: String
    let title: String
    let artist: String
    let durationMs: Int64
}