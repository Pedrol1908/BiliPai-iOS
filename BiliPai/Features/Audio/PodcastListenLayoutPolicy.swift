import Foundation

/// 上游 PodcastListenLayoutPolicy.kt 的 Swift 对照：播客进度跳转/速度标签/播放模式/封面与卡片尺寸/竖滑同步。
let PODCAST_SEEK_STEP_MS: Int64 = 15_000

enum PodcastVerticalSyncAction: Equatable {
    case none, animateAdjacent, snapWithDirectionalSlide
}

struct PodcastVerticalSyncDecision: Equatable {
    let action: PodcastVerticalSyncAction
    let directionSign: Int
}

struct PodcastVerticalPageVisualState: Equatable {
    let scale: Float
    let alpha: Float
}

struct PodcastMediaCardSizeDp: Equatable {
    let widthDp: Int
    let heightDp: Int
    let aspectRatio: Float
}

enum PodcastListenLayoutPolicy {
    static func resolvePodcastSeekTargetMs(currentPositionMs: Int64, deltaMs: Int64, durationMs: Int64) -> Int64 {
        let maxDuration = durationMs > 0 ? durationMs : Int64.max
        return min(max(max(currentPositionMs, 0) + deltaMs, 0), maxDuration)
    }

    static func formatPodcastActionCount(count: Int, fallbackLabel: String, statFormatter: (Int64) -> String = { String($0) }) -> String {
        count <= 0 ? fallbackLabel : statFormatter(Int64(count))
    }

    static func formatPodcastSpeedLabel(speed: Float) -> String {
        let safeSpeed = (speed.isFinite && speed > 0) ? speed : 1
        let hundredths = Int((safeSpeed * 100).rounded())
        let tenths = hundredths / 10
        if hundredths % 100 == 0 { return String(hundredths / 100) + ".0x" }
        if hundredths % 10 == 0 { return String(tenths / 10) + "." + String(tenths % 10) + "x" }
        return String(format: "%.2fx", Double(hundredths) / 100)
    }

    static func resolvePodcastPlayModeShortLabel(mode: MusicPlayMode, shuffleEnabled: Bool) -> String {
        if shuffleEnabled || mode == .shuffle { return "随机" }
        if mode == .repeatOne { return "单曲" }
        if mode == .repeatAll { return "循环" }
        return "顺序"
    }

    static func resolveNextPodcastPlayMode(mode: MusicPlayMode, shuffleEnabled: Bool) -> (MusicPlayMode, Bool) {
        if shuffleEnabled || mode == .shuffle { return (.repeatOne, false) }
        if mode == .repeatOne { return (.repeatAll, false) }
        if mode == .repeatAll { return (.sequential, false) }
        return (.shuffle, true)
    }

    static func resolvePodcastSleepTimerShortLabel(_ sleepTimerValue: String?) -> String {
        let trimmed = (sleepTimerValue ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty || trimmed == "未开启" || trimmed == "关闭" { return "定时" }
        if trimmed.contains("播完") { return "播完停" }
        let replaced = trimmed.replacingOccurrences(of: "分钟", with: "分").replacingOccurrences(of: "小时", with: "时")
        return String(replaced.prefix(6))
    }

    static func resolvePodcastAuthorDisplay(_ artist: String) -> String {
        let trimmed = artist.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return "@未知UP主" }
        return trimmed.hasPrefix("@") ? trimmed : "@" + trimmed
    }

    static func shouldShowPodcastTitleExpandToggle(titleOverflow: Bool, description: String) -> Bool {
        titleOverflow || !description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    static func resolvePodcastArtworkWidthDp(availableWidthDp: Int, availableHeightDp: Int, isExpandedLayout: Bool) -> Int {
        if availableWidthDp <= 0 || availableHeightDp <= 0 { return 0 }
        let horizontalReserved = isExpandedLayout ? 48 : 44
        let maxByWidth = max(availableWidthDp - horizontalReserved, 160)
        let verticalBudgetForCard = max(availableHeightDp - (isExpandedLayout ? 300 : 360), 120)
        let maxByHeight = Int((Float(verticalBudgetForCard) * 16 / 10).rounded())
        let ceiling = isExpandedLayout ? 420 : 390
        return max(min(maxByWidth, maxByHeight, ceiling), 160)
    }

    static func resolvePodcastVerticalSyncDecision(currentPage: Int, targetIndex: Int, itemCount: Int) -> PodcastVerticalSyncDecision {
        if itemCount <= 0 || targetIndex < 0 || targetIndex >= itemCount || targetIndex == currentPage { return PodcastVerticalSyncDecision(action: .none, directionSign: 0) }
        let delta = targetIndex - currentPage
        if abs(delta) == 1 { return PodcastVerticalSyncDecision(action: .animateAdjacent, directionSign: delta > 0 ? 1 : -1) }
        let directionSign: Int
        if currentPage == itemCount - 1 && targetIndex == 0 { directionSign = 1 }
        else if currentPage == 0 && targetIndex == itemCount - 1 { directionSign = -1 }
        else { directionSign = delta > 0 ? 1 : -1 }
        return PodcastVerticalSyncDecision(action: .snapWithDirectionalSlide, directionSign: directionSign)
    }

    static func resolvePodcastVerticalPageVisualState(pageOffset: Float) -> PodcastVerticalPageVisualState {
        let distance = min(max(abs(pageOffset), 0), 1)
        return PodcastVerticalPageVisualState(scale: 1 - 0.06 * distance, alpha: 1 - 0.28 * distance)
    }

    static func resolvePodcastTabletopArtworkWidthDp(availableWidthDp: Int, upperHeightDp: Int) -> Int {
        if availableWidthDp <= 0 || upperHeightDp <= 0 { return 0 }
        let maxByWidth = max(Int((Float(availableWidthDp - 68) / 2 * 0.92).rounded()), 120)
        let maxByHeight = Int((Float(max(upperHeightDp - 24, 80)) * 16 / 10).rounded())
        return max(min(maxByWidth, maxByHeight, 360), 120)
    }

    static func resolvePodcastMediaCardAspectRatio(videoWidth: Int, videoHeight: Int) -> Float {
        if videoWidth <= 0 || videoHeight <= 0 { return 16.0 / 10.0 }
        let raw = Float(videoWidth) / Float(videoHeight)
        if videoHeight > videoWidth { return min(max(raw, 9.0 / 16.0), 0.85) }
        return min(max(raw, 1), 16.0 / 9.0)
    }

    static func resolvePodcastMediaCardSizeDp(availableWidthDp: Int, availableHeightDp: Int, videoWidth: Int, videoHeight: Int, isExpandedLayout: Bool = false) -> PodcastMediaCardSizeDp {
        if availableWidthDp <= 0 || availableHeightDp <= 0 { return PodcastMediaCardSizeDp(widthDp: 0, heightDp: 0, aspectRatio: 16.0 / 10.0) }
        let aspectRatio = resolvePodcastMediaCardAspectRatio(videoWidth: videoWidth, videoHeight: videoHeight)
        let isPortrait = videoHeight > videoWidth && videoWidth > 0
        let horizontalReserved = isExpandedLayout ? 32 : 24
        let verticalReserved = isPortrait ? 12 : 20
        let maxWidthDp = min(max(availableWidthDp - horizontalReserved, 120), isExpandedLayout ? 440 : 400)
        let maxHeightDp = max(availableHeightDp - verticalReserved, 120)
        let widthDp: Int
        let heightDp: Int
        if Float(maxWidthDp) / aspectRatio <= Float(maxHeightDp) {
            widthDp = maxWidthDp
            heightDp = max(Int((Float(maxWidthDp) / aspectRatio).rounded()), 100)
        } else {
            heightDp = maxHeightDp
            widthDp = max(Int((Float(maxHeightDp) * aspectRatio).rounded()), 100)
        }
        return PodcastMediaCardSizeDp(widthDp: widthDp, heightDp: heightDp, aspectRatio: aspectRatio)
    }

    static func resolvePodcastCardSubtitleOverlayVisible(overlayEnabledByUser: Bool, hasAdjacentLyricsPane: Bool) -> Bool {
        overlayEnabledByUser && !hasAdjacentLyricsPane
    }
}