import Foundation

/// 上游 video/screen/VideoDetailEntryWorkHandoff.kt 的 Swift 对照：转场后按帧错峰放行播放/评论/推荐；评论与推荐不等待视频首帧或缓冲完成。
enum VideoDetailEntryHandoffWorkPhase: Int, Comparable, Equatable {
    case content = 0, playback = 1, comments = 2, related = 3

    static func < (lhs: VideoDetailEntryHandoffWorkPhase, rhs: VideoDetailEntryHandoffWorkPhase) -> Bool { lhs.rawValue < rhs.rawValue }
}

/// 推进条件：内容已就绪且页面可见；非错峰模式直接跳到相关推荐阶段。
func resolveVideoDetailEntryWorkPhase(staggerWork: Bool, contentReady: Bool, isVisible: Bool, currentPhase: VideoDetailEntryHandoffWorkPhase) -> VideoDetailEntryHandoffWorkPhase {
    if !staggerWork { return .related }
    if !contentReady || !isVisible || currentPhase == .related { return currentPhase }
    switch currentPhase {
    case .content: return .playback
    case .playback: return .comments
    case .comments: return .related
    case .related: return .related
    }
}

/// 需要执行的阶段序列（startPhase 之后逐阶段推进）。
func resolveVideoDetailEntryWorkPlan(startPhase: VideoDetailEntryHandoffWorkPhase) -> [VideoDetailEntryHandoffWorkPhase] {
    var phases: [VideoDetailEntryHandoffWorkPhase] = []
    if startPhase < .playback { phases.append(.playback) }
    if startPhase < .comments { phases.append(.comments) }
    if startPhase < .related { phases.append(.related) }
    return phases
}

/// 各阶段等待帧数：正文放置后再等 2 帧放行播放；播放器放置后等 2 帧放行评论；再等 2 帧放行推荐。
func resolveVideoDetailEntryPhaseFrameDelays(startPhase: VideoDetailEntryHandoffWorkPhase) -> (playback: Int, comments: Int, related: Int) {
    (playback: startPhase < .playback ? 2 : 0, comments: startPhase < .comments ? 2 : 0, related: startPhase < .related ? 2 : 0)
}

func shouldReleaseVideoCardCaptureAfterEntryWork(schedule: [VideoDetailEntryHandoffWorkPhase], currentPhase: VideoDetailEntryHandoffWorkPhase) -> Bool {
    schedule.contains { $0 > currentPhase } == false && currentPhase == .related
}