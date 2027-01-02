import Foundation

/// 上游 video/ui/overlay/PlayerOverlayModels.kt 的 Swift 对照：播放器覆盖层模型（PlaybackDebugInfo 26 字段默认空串；DebugStatRow；PlaybackInsightLevel LIVE/ATTENTION/UNAVAILABLE；PlaybackInsightSection 五分区 概览/视频/音频/播放/事件 及资源键 w9v_insight_tab_*；isSoftwareVideoDecoderType 匹配「软件解码」「軟體解碼」或忽略大小写 Software；调试行仅保留非空值；洞察等级：掉帧>0 或软件解码或解码类型空且解码器含 software/omx.google/c2.android 判 ATTENTION，全空判 UNAVAILABLE，否则 LIVE；展示：摘要取 分辨率/视频编码/帧率 去空后以 · 连接不足则退 playbackState 再退「等待播放器数据」；状态文本优先 掉帧警告 否则 掉帧文案 w9v_insight_dropped_frames_fmt 否则 软件解码提示 否则 实时数据；五分区各行过滤空值后空分区丢弃；HUD 显示门控 OFF/无测量数据/锁屏 均不显示）。
struct PlaybackDebugInfoSpec: Equatable {
    var resolution: String = ""
    var videoBitrate: String = ""
    var audioBitrate: String = ""
    var videoCodec: String = ""
    var audioCodec: String = ""
    var frameRate: String = ""
    var videoDecoder: String = ""
    var videoDecoderType: String = ""
    var videoDecoderPreference: String = ""
    var videoDecoderFallbackReason: String = ""
    var videoDecoderDropWarning: String = ""
    var audioDecoder: String = ""
    var playbackState: String = ""
    var playWhenReady: String = ""
    var isPlaying: String = ""
    var firstFrame: String = ""
    var droppedFrames: String = ""
    var bandwidthEstimate: String = ""
    var playerViewport: String = ""
    var cdnHost: String = ""
    var cdnIndex: String = ""
    var networkType: String = ""
    var forwardBuffer: String = ""
    var lastLoadError: String = ""
    var lastVideoEvent: String = ""
    var lastAudioEvent: String = ""
}

let PLAYBACK_ISSUE_STUTTER_THRESHOLD_MS: Int64 = 10000
let PLAYBACK_ISSUE_BLACK_SCREEN_THRESHOLD_MS: Int64 = 5000
let PLAYBACK_ISSUE_NO_RESPONSE_THRESHOLD_MS: Int64 = 2000
let PLAYBACK_INSIGHT_SECTION_RESOURCES: [String: String] = [
    "OVERVIEW": "w9v_insight_tab_overview",
    "VIDEO": "w9v_insight_tab_video",
    "AUDIO": "w9v_insight_tab_audio",
    "RUNTIME": "w9v_insight_tab_runtime",
    "EVENTS": "w9v_insight_tab_events"
]
let PLAYBACK_INSIGHT_WAITING_RESOURCE = "w9v_insight_waiting_data"
let PLAYBACK_INSIGHT_LIVE_DATA_RESOURCE = "w9v_insight_live_data"
let PLAYBACK_INSIGHT_SW_DECODER_RESOURCE = "w9v_insight_sw_decoder_active"
let PLAYBACK_INSIGHT_DROPPED_FRAMES_FMT = "w9v_insight_dropped_frames_fmt"
let PLAYBACK_INSIGHT_ROW_CANDIDATE_COUNT = 26

func isSoftwareVideoDecoderTypeSpec(_ videoDecoderType: String) -> Bool {
    let t = videoDecoderType.trimmingCharacters(in: .whitespacesAndNewlines)
    if t == "软件解码" || t == "軟體解碼" { return true }
    return t.caseInsensitiveCompare("Software") == .orderedSame
}

func resolvePlaybackInsightLevelSpec(_ info: PlaybackDebugInfoSpec) -> String {
    let decoder = info.videoDecoder.lowercased()
    let dropped = Int(info.droppedFrames) ?? 0
    if dropped > 0 || isSoftwareVideoDecoderTypeSpec(info.videoDecoderType) { return "ATTENTION" }
    if info.videoDecoderType.trimmingCharacters(in: .whitespaces).isEmpty {
        if decoder.contains("software") || decoder.contains("omx.google") || decoder.contains("c2.android") { return "ATTENTION" }
    }
    if info == PlaybackDebugInfoSpec() { return "UNAVAILABLE" }
    return "LIVE"
}

func resolvePlaybackDebugRowCountSpec(_ info: PlaybackDebugInfoSpec) -> Int {
    let values = [info.resolution, info.videoBitrate, info.audioBitrate, info.videoCodec, info.audioCodec, info.frameRate, info.videoDecoder, info.videoDecoderType, info.videoDecoderPreference, info.videoDecoderFallbackReason, info.videoDecoderDropWarning, info.audioDecoder, info.playbackState, info.playWhenReady, info.isPlaying, info.firstFrame, info.droppedFrames, info.bandwidthEstimate, info.playerViewport, info.cdnHost, info.cdnIndex, info.networkType, info.forwardBuffer, info.lastLoadError, info.lastVideoEvent, info.lastAudioEvent]
    return values.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }.count
}

func resolvePlaybackInsightStatusKindSpec(_ info: PlaybackDebugInfoSpec, rowCount: Int, droppedFrames: Int, usesSoftwareDecoder: Bool) -> String {
    if rowCount == 0 { return "waiting" }
    if !info.videoDecoderDropWarning.trimmingCharacters(in: .whitespaces).isEmpty { return "dropWarning" }
    if droppedFrames > 0 { return "droppedFrames" }
    if usesSoftwareDecoder { return "softwareDecoder" }
    return "live"
}

func resolvePlaybackInsightSummaryPartsSpec(_ info: PlaybackDebugInfoSpec) -> [String] {
    [info.resolution, info.videoCodec, info.frameRate].filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }.prefix(3).map { $0 }
}

func shouldShowPlaybackInsightHudSpec(mode: String, hasMeasuredData: Bool, controlsVisible: Bool, screenLocked: Bool) -> Bool {
    if mode == "OFF" || !hasMeasuredData || screenLocked { return false }
    return true
}

func resolvePlaybackIssueThresholdMsSpec(type: String) -> Int64 {
    switch type {
    case "STUTTER": return PLAYBACK_ISSUE_STUTTER_THRESHOLD_MS
    case "BLACK_SCREEN": return PLAYBACK_ISSUE_BLACK_SCREEN_THRESHOLD_MS
    case "NO_RESPONSE": return PLAYBACK_ISSUE_NO_RESPONSE_THRESHOLD_MS
    default: return PLAYBACK_ISSUE_NO_RESPONSE_THRESHOLD_MS
    }
}

func resolvePlaybackInsightSectionResourceSpec(section: String) -> String? {
    PLAYBACK_INSIGHT_SECTION_RESOURCES[section]
}

func resolvePlaybackInsightTitleFallbackSpec(section: String) -> String {
    switch section {
    case "OVERVIEW": return "概览"
    case "VIDEO": return "视频"
    case "AUDIO": return "音频"
    case "RUNTIME": return "播放"
    case "EVENTS": return "事件"
    default: return ""
    }
}

func resolveCenterLoadingReasonSpec(reason: String) -> String {
    reason == "QUALITY_SWITCH" ? "换线中" : "缓冲中"
}

func resolvePlaybackProgressMarkerColorKeySpec(category: String) -> String {
    category
}

func shouldDisplayPlaybackIssueSignalSpec(thresholdReached: Bool, hasSignal: Bool) -> Bool {
    thresholdReached && hasSignal
}

func resolvePlaybackUserActionTypeSpec(isPlaying: Bool) -> String {
    isPlaying ? "PLAY" : "PAUSE"
}

func resolvePlaybackInsightPanelLayoutSpec(widthDp: Int, maxHeightDp: Int, edgePaddingDp: Int) -> String {
    "\(widthDp)x\(maxHeightDp)+\(edgePaddingDp)"
}

func shouldShowPlaybackInsightStatusSpec(level: String) -> Bool {
    level != "UNAVAILABLE"
}