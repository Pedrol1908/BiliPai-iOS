import Foundation

/// 上游 video/viewmodel/BpxPlayerTrackMergePolicy.kt 的 Swift 对照：BPX 章节标记合入原生进度点、外挂字幕 cue 转换与虚拟字幕轨合并。
let BPX_EXTERNAL_SUBTITLE_URL = "bpx://external-subtitle"
let BPX_EXTERNAL_SUBTITLE_LAN = "bpx-ext"
let BPX_EXTERNAL_SUBTITLE_ID_STR = "bpx_external_track"

struct BpxPlayerMarker: Equatable {
    let startSec: Double
    let endSec: Double?
    let label: String

    init(startSec: Double, endSec: Double? = nil, label: String = "") {
        self.startSec = startSec
        self.endSec = endSec
        self.label = label
    }
}

struct BpxViewPointMarker: Equatable {
    let content: String
    let from: Int
    let to: Int
    let type: Int
}

struct BpxExternalSubtitleCue: Equatable {
    let fromSec: Double
    let toSec: Double
    let content: String
}

struct BpxSubtitleTrackMeta: Equatable {
    let id: Int64
    let idStr: String
    let lan: String
    let lanDoc: String
    let subtitleUrl: String
    let aiStatus: Int
    let aiType: Int
    let type: Int
}

func mergeBpxMarkersIntoViewPoints(officialViewPoints: [BpxViewPointMarker], markers: [BpxPlayerMarker], durationSec: Int64) -> [BpxViewPointMarker] {
    if markers.isEmpty { return officialViewPoints }
    let safeDuration = Int(max(durationSec, 0))
    let sortedMarkers = markers.filter { $0.startSec.isFinite && $0.startSec >= 0 }.sorted { $0.startSec < $1.startSec }
    if sortedMarkers.isEmpty { return officialViewPoints }
    var bpxViewPoints: [BpxViewPointMarker] = []
    for (index, marker) in sortedMarkers.enumerated() {
        let fromSec = max(Int(marker.startSec.rounded()), 0)
        if safeDuration > 0 && fromSec >= safeDuration { continue }
        let nextStart: Int? = index + 1 < sortedMarkers.count ? Int(sortedMarkers[index + 1].startSec.rounded()) : nil
        let explicitEnd: Int? = {
            guard let endSec = marker.endSec, endSec.isFinite, endSec > marker.startSec else { return nil }
            return Int(endSec.rounded())
        }()
        let rawEnd = explicitEnd ?? nextStart ?? safeDuration
        let toSec = safeDuration > 0 ? min(max(rawEnd, fromSec), safeDuration) : max(rawEnd, fromSec)
        let trimmedLabel = marker.label.trimmingCharacters(in: .whitespacesAndNewlines)
        let label = trimmedLabel.isEmpty ? "扩展标记" : trimmedLabel
        bpxViewPoints.append(BpxViewPointMarker(content: "✦ \(label)", from: fromSec, to: toSec, type: 2))
    }
    if bpxViewPoints.isEmpty { return officialViewPoints }
    var merged = officialViewPoints
    for candidate in bpxViewPoints {
        let overlaps = merged.contains { abs($0.from - candidate.from) <= 1 }
        if !overlaps { merged.append(candidate) }
    }
    return merged.sorted { $0.from < $1.from }
}

func mapBpxSubtitlesToCues(subtitles: [BpxExternalSubtitleCue]) -> [SubtitleCue] {
    if subtitles.isEmpty { return [] }
    var cues: [SubtitleCue] = []
    for cue in subtitles {
        let text = cue.content.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.isEmpty || !cue.fromSec.isFinite || !cue.toSec.isFinite { continue }
        let startMs = max(Int64((cue.fromSec * 1000.0).rounded()), 0)
        let endMs = Int64((cue.toSec * 1000.0).rounded())
        if endMs <= startMs { continue }
        cues.append(SubtitleCue(content: text, startMs: startMs, endMs: endMs))
    }
    return cues.sorted { $0.startMs < $1.startMs }
}

func buildBpxExternalSubtitleTrackMeta(label: String = "BPX 外挂字幕") -> BpxSubtitleTrackMeta {
    BpxSubtitleTrackMeta(id: -900_001, idStr: BPX_EXTERNAL_SUBTITLE_ID_STR, lan: BPX_EXTERNAL_SUBTITLE_LAN, lanDoc: label, subtitleUrl: BPX_EXTERNAL_SUBTITLE_URL, aiStatus: 0, aiType: 0, type: 0)
}

func mergeBpxExternalSubtitleTrack(existingTracks: [BpxSubtitleTrackMeta], hasExternalCues: Bool) -> [BpxSubtitleTrackMeta] {
    let withoutOld = existingTracks.filter { $0.subtitleUrl != BPX_EXTERNAL_SUBTITLE_URL }
    if !hasExternalCues { return withoutOld }
    return withoutOld + [buildBpxExternalSubtitleTrackMeta()]
}