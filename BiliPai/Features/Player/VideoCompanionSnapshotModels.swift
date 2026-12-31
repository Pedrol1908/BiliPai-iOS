import Foundation

/// 上游 VideoCompanionSnapshotModels.kt 的 Swift 对照：陪伴播放窗口/章节切分/轨道与播放快照模型。
struct VideoCompanionWindow: Equatable {
    let startMs: Int64
    let endMs: Int64
}

struct CompanionTrack {
    let key: String
    let label: String
    let load: () async -> [SubtitleCue]
}

struct CompanionChapter: Equatable {
    let title: String
    let window: VideoCompanionWindow
}

enum VideoCompanionSnapshotPolicy {
    static func companionChapters(duration: Int64, markers: [(Int64, String)]) -> [CompanionChapter] {
        if duration <= 0 { return [] }
        var seen = Set<Int64>()
        var points: [(Int64, String)] = []
        for marker in markers where marker.0 >= 0 && marker.0 < duration {
            if seen.insert(marker.0).inserted { points.append(marker) }
        }
        points.sort { $0.0 < $1.0 }
        let starts: [(Int64, String)]
        if points.isEmpty || (points.count == 1 && points[0].0 == 0) {
            var generated: [(Int64, String)] = []
            var cursor: Int64 = 0
            while cursor < duration {
                generated.append((cursor, ""))
                cursor += 300_000
            }
            starts = generated
        } else if points[0].0 > 0 {
            starts = [(0, "开篇")] + points
        } else {
            starts = points
        }
        return starts.enumerated().map { index, pair in
            let (start, label) = pair
            let trimmed = label.trimmingCharacters(in: .whitespacesAndNewlines)
            let title = trimmed.isEmpty ? "第 \(index + 1) 节" : label
            let end = index + 1 < starts.count ? starts[index + 1].0 : duration
            return CompanionChapter(title: title, window: VideoCompanionWindow(startMs: start, endMs: end))
        }
    }
}

struct VideoCompanionPlaybackSnapshot {
    var bvid: String
    var cid: Int64
    var pageIndex: Int
    var cidCount: Int
    var pageTitle: String
    var videoTitle: String
    var videoDescription: String
    var positionMs: Int64
    var trackKey: String
    var trackLabel: String
    var cues: [SubtitleCue]
    var hasAlternateSubtitleTracks: Bool
    var hasOfficialSummary: Bool
    var dataAccountScope: String
    var durationMs: Int64 = 0
    var tracks: [CompanionTrack] = []
    var loadSource: (() async -> Void)? = nil
    var chapters: [CompanionChapter] = []
    var aid: Int64 = 0
    var upMid: Int64 = 0
}