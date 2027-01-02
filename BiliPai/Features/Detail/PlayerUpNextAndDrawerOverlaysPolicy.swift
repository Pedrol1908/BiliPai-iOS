import Foundation

/// 上游 video/ui/components/PlayerUpNextAndDrawerOverlays.kt 的 Swift 对照：播完推荐（8s 倒计时窗口、30s 最小时长、队列优先、末页/PiP/锁屏/已关闭门控）与全屏抽屉初始页签。
let END_SCREEN_COUNTDOWN_WINDOW_MS: Int64 = 8_000
let END_SCREEN_MIN_VIDEO_DURATION_MS: Int64 = 30_000

struct EndScreenNextVideoSpec: Equatable {
    let bvid: String
    let cid: Int64
    let title: String
    let pic: String
    let durationSeconds: Int
}

struct EndScreenQueuedNextSpec: Equatable {
    let bvid: String
    let cid: Int64
    let title: String
    let cover: String
    let durationSeconds: Int64
}

func resolveEndScreenNextVideoSpec(currentBvid: String, related: [EndScreenNextVideoSpec], queuedNext: EndScreenQueuedNextSpec?) -> EndScreenNextVideoSpec? {
    if let queued = queuedNext, !queued.bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, queued.bvid != currentBvid {
        return EndScreenNextVideoSpec(bvid: queued.bvid, cid: queued.cid, title: queued.title, pic: queued.cover, durationSeconds: Int(queued.durationSeconds))
    }
    return related.first { !$0.bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && $0.bvid != currentBvid }
}

func resolveEndScreenCountdownSecondsSpec(positionMs: Int64, durationMs: Int64, windowMs: Int64 = END_SCREEN_COUNTDOWN_WINDOW_MS) -> Int? {
    if durationMs < END_SCREEN_MIN_VIDEO_DURATION_MS { return nil }
    let remainingMs = durationMs - positionMs
    if remainingMs <= 0 || remainingMs > windowMs { return nil }
    return max(Int(ceil(Double(remainingMs) / 1000.0)), 1)
}

func shouldShowEndScreenNextCardSpec(enabled: Bool, allowAutoNext: Bool = true, hasNextPage: Bool = false, isInPipMode: Bool, isScreenLocked: Bool, dismissed: Bool, hasNextVideo: Bool, countdownSeconds: Int?) -> Bool {
    enabled && allowAutoNext && !hasNextPage && !isInPipMode && !isScreenLocked && !dismissed && hasNextVideo && countdownSeconds != nil
}

enum FullscreenDrawerTabSpec: Equatable {
    case related
    case queue
}

func resolveFullscreenDrawerInitialTabSpec(hasRelatedVideos: Bool, hasQueuedItems: Bool) -> FullscreenDrawerTabSpec {
    if !hasRelatedVideos && hasQueuedItems { return .queue }
    return .related
}