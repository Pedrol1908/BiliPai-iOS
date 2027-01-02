import Foundation

/// 上游 video/usecase/SponsorBlockUseCase.kt 的 Swift 对照：SponsorBlock 片段状态机（加载片段、按播放位置匹配当前片段、自动跳过已跳过 UUID 去重、否则显示跳过按钮）。
struct SponsorBlockSegmentSpec: Equatable {
    var uuid: String
    var startSeconds: Double
    var endSeconds: Double
    var category: String
}

struct SponsorBlockPlaybackState: Equatable {
    var segments: [SponsorBlockSegmentSpec] = []
    var currentSegmentUuid: String? = nil
    var showSkipButton: Bool = false
    var autoSkippedUuids: [String] = []
}

func resolveSponsorBlockActiveSegment(segments: [SponsorBlockSegmentSpec], positionSeconds: Double) -> SponsorBlockSegmentSpec? {
    segments.first { positionSeconds >= $0.startSeconds && positionSeconds < $0.endSeconds }
}

func resolveSponsorBlockPlaybackState(_ state: inout SponsorBlockPlaybackState, positionSeconds: Double, autoSkipEnabled: Bool) -> String {
    guard let segment = resolveSponsorBlockActiveSegment(segments: state.segments, positionSeconds: positionSeconds) else {
        state.currentSegmentUuid = nil
        state.showSkipButton = false
        return "NONE"
    }
    state.currentSegmentUuid = segment.uuid
    if autoSkipEnabled {
        if state.autoSkippedUuids.contains(segment.uuid) {
            state.showSkipButton = false
            return "NONE"
        }
        state.autoSkippedUuids.append(segment.uuid)
        state.showSkipButton = false
        return "AUTO_SKIP"
    }
    state.showSkipButton = true
    return "SHOW_BUTTON"
}

func resolveSponsorBlockSkipTargetSeconds(_ segment: SponsorBlockSegmentSpec) -> Double { max(segment.endSeconds, segment.startSeconds) }