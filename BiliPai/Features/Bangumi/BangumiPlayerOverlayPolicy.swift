import Foundation

/// 上游 bangumi/BangumiPlayerOverlayPolicy.kt 的 Swift 对照：番剧播放浮层（快进 90s、画质标签/选项、选集分页、待播态与控制栏/进度保存门控）。
enum BangumiOverlayUnsupportedAction: Equatable {
    case like, dislike, coin
}

func resolveBangumiQuickSeekTargetPosition(positionMs: Int64, durationMs: Int64) -> Int64? {
    guard durationMs > 0 else { return nil }
    return min(min(max(positionMs, 0), durationMs) + 90_000, durationMs)
}

func resolveBangumiOverlayQualityLabel(currentQuality: Int, acceptQuality: [Int], acceptDescription: [String]) -> String {
    guard let index = acceptQuality.firstIndex(of: currentQuality), index < acceptDescription.count else { return "自动" }
    let label = acceptDescription[index]
    return label.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "自动" : label
}

func resolveBangumiOverlaySwitchableQualityIds(acceptQuality: [Int]) -> [Int] {
    var seen = Set<Int>()
    return acceptQuality.filter { $0 > 0 && seen.insert($0).inserted }
}

struct BangumiFormatLabel: Equatable {
    var quality: Int
    var displayDesc: String = ""
    var newDescription: String = ""
    var description: String = ""
}

struct BangumiQualityOptions: Equatable {
    let ids: [Int]
    let labels: [String]
}

func resolveBangumiQualityFallbackLabel(_ quality: Int) -> String {
    switch quality {
    case 127: return "8K 超高清"
    case 126: return "杜比视界"
    case 125: return "HDR 真彩"
    case 120: return "4K 超清"
    case 116: return "1080P 60帧"
    case 112: return "1080P 高码率"
    case 100: return "智能修复"
    case 80: return "1080P 高清"
    case 74: return "720P 60帧"
    case 64: return "720P 高清"
    case 32: return "480P 清晰"
    case 16: return "360P 流畅"
    case 6: return "240P 极速"
    default: return "画质 \(quality)"
    }
}

func resolveBangumiQualityOptions(acceptQuality: [Int] = [], acceptDescription: [String] = [], supportFormats: [BangumiFormatLabel] = [], videoTrackIds: [Int] = []) -> BangumiQualityOptions {
    var apiLabels: [Int: String] = [:]
    for (index, quality) in acceptQuality.enumerated() where index < acceptDescription.count {
        let label = acceptDescription[index]
        if !label.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { apiLabels[quality] = label }
    }
    var formatLabels: [Int: String] = [:]
    for format in supportFormats {
        let candidates = [format.displayDesc, format.newDescription, format.description]
        let label = candidates.first { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty } ?? ""
        formatLabels[format.quality] = label
    }
    var seen = Set<Int>()
    let ids = (acceptQuality + supportFormats.map { $0.quality } + videoTrackIds)
        .filter { $0 > 0 && seen.insert($0).inserted }
        .sorted(by: >)
    let labels = ids.map { quality -> String in
        if let api = apiLabels[quality] { return api }
        if let format = formatLabels[quality], !format.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return format }
        return resolveBangumiQualityFallbackLabel(quality)
    }
    return BangumiQualityOptions(ids: ids, labels: labels)
}

struct BangumiEpisodeInput: Equatable {
    let id: Int64
    let cid: Int64
    let durationMs: Int64
    var part: String = ""
    var title: String = ""

    init(id: Int64, cid: Int64, durationMs: Int64 = 0, part: String = "", title: String = "") {
        self.id = id
        self.cid = cid
        self.durationMs = durationMs
        self.part = part
        self.title = title
    }
}

struct BangumiOverlayPage: Equatable {
    let cid: Int64
    let page: Int
    let from: String
    let part: String
    let duration: Int64
}

func buildBangumiOverlayEpisodeLabel(_ episode: BangumiEpisodeInput, index: Int) -> String {
    let part = episode.part.trimmingCharacters(in: .whitespacesAndNewlines)
    if !part.isEmpty { return part }
    let title = episode.title.trimmingCharacters(in: .whitespacesAndNewlines)
    if !title.isEmpty { return title }
    return "第\(index + 1)话"
}

func buildBangumiOverlayPages(episodes: [BangumiEpisodeInput]) -> [BangumiOverlayPage] {
    episodes.enumerated().map { index, episode in
        BangumiOverlayPage(
            cid: episode.cid,
            page: index + 1,
            from: "bangumi",
            part: buildBangumiOverlayEpisodeLabel(episode, index: index),
            duration: max(episode.durationMs / 1000, 0)
        )
    }
}

func resolveBangumiOverlayCurrentPageIndex(episodes: [BangumiEpisodeInput], currentEpisodeId: Int64) -> Int {
    episodes.firstIndex { $0.id == currentEpisodeId } ?? 0
}

func resolveBangumiEpisodeForPageSelection(episodes: [BangumiEpisodeInput], selectedPageIndex: Int) -> BangumiEpisodeInput? {
    episodes.indices.contains(selectedPageIndex) ? episodes[selectedPageIndex] : nil
}

func resolveBangumiUnsupportedOverlayActionMessage(_ action: BangumiOverlayUnsupportedAction) -> String {
    switch action {
    case .like: return "番剧暂不支持点赞操作"
    case .dislike: return "番剧暂不支持点踩操作"
    case .coin: return "番剧暂不支持投币操作"
    }
}

func resolveBangumiOverlayShareTitle(title: String, subtitle: String) -> String {
    let parts = [title, subtitle].map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
    return parts.isEmpty ? "番剧" : parts.joined(separator: " ")
}

func shouldShowBangumiOverlayDislikeAction() -> Bool { false }

/// 番剧手动起播待播态：关闭自动播放且未手动点播时，从入页 Loading 到媒体就绪全程保持待播态；加载失败让位给错误提示层。
func resolveBangumiWaitingForManualStart(isLoadFailed: Bool, playWhenReady: Bool, currentPositionMs: Int64, autoPlayEnabled: Bool, hasManualStartPlaybackIntent: Bool, hasPlayedCurrentMedia: Bool) -> Bool {
    if isLoadFailed { return false }
    if autoPlayEnabled { return false }
    if hasPlayedCurrentMedia || hasManualStartPlaybackIntent { return false }
    return !playWhenReady || currentPositionMs <= 0
}

/// 媒体尚未就绪（入页 Loading）或处于手动待播态时隐藏 00:00/00:00 控制栏。
func shouldShowBangumiPlayerControls(showControls: Bool, waitingForManualStart: Bool, mediaReady: Bool, gestureActive: Bool, isInPipMode: Bool) -> Bool {
    showControls && !waitingForManualStart && mediaReady && !gestureActive && !isInPipMode
}

/// 未实际起播前不得把 0ms 写入本地进度缓存，防止覆盖用户原有的续播位置。
func shouldSaveBangumiLocalProgressOnHeartbeat(bvid: String, isPlaying: Bool, requirePlaying: Bool, currentPositionMs: Int64) -> Bool {
    if bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return false }
    if isPlaying { return true }
    return !requirePlaying && currentPositionMs > 0
}

enum BangumiPlaybackState: Equatable {
    case idle, buffering, ready, ended, unknown
}

struct BangumiPlaybackDebugSnapshot: Equatable {
    var episodeId: Int64 = 0
    var cid: Int64 = 0
    var playbackState: BangumiPlaybackState = .idle
    var playWhenReady: Bool = false
    var isPlaying: Bool = false
    var firstFrameRendered: Bool = false
    var lastVideoEvent: String = ""

    func resetForEpisode(episodeId: Int64, cid: Int64) -> BangumiPlaybackDebugSnapshot {
        BangumiPlaybackDebugSnapshot(episodeId: episodeId, cid: cid, lastVideoEvent: "waiting first frame")
    }
}

struct BangumiPlaybackDebugInfo: Equatable {
    let playbackState: String
    let playWhenReady: String
    let isPlaying: String
    let firstFrame: String
    let lastVideoEvent: String
}

func resolveBangumiPlaybackStateName(_ state: BangumiPlaybackState) -> String {
    switch state {
    case .idle: return "IDLE"
    case .buffering: return "BUFFERING"
    case .ready: return "READY"
    case .ended: return "ENDED"
    case .unknown: return "UNKNOWN"
    }
}

func resolveBangumiPlaybackDebugInfo(_ snapshot: BangumiPlaybackDebugSnapshot) -> BangumiPlaybackDebugInfo {
    let event: String
    if !snapshot.lastVideoEvent.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
        event = snapshot.lastVideoEvent
    } else {
        event = snapshot.firstFrameRendered ? "rendered" : "waiting first frame"
    }
    return BangumiPlaybackDebugInfo(
        playbackState: resolveBangumiPlaybackStateName(snapshot.playbackState),
        playWhenReady: snapshot.playWhenReady ? "true" : "false",
        isPlaying: snapshot.isPlaying ? "true" : "false",
        firstFrame: snapshot.firstFrameRendered ? "rendered" : "",
        lastVideoEvent: event
    )
}